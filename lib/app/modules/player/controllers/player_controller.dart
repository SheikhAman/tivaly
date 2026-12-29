import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:media_kit/media_kit.dart';
import 'package:media_kit_video/media_kit_video.dart';
import '../../../core/services/dead_channel_service.dart';
import '../../../data/models/channel_model.dart';
import '../../home/controllers/history_controller.dart';

enum PlaybackStatus { loading, playing, error }

/// Controls video playback lifecycle, stream error detection, gestures, and channel switching.
class PlayerController extends GetxController {
  late final Player player;
  late final VideoController videoController;

  late final List<ChannelModel> playlist;
  late final Rx<ChannelModel> currentChannel;

  final status = PlaybackStatus.loading.obs;

  // Playback & Audio States
  final isPlaying = true.obs;
  final isMuted = false.obs;
  final volume = 100.0.obs;
  final brightness = 1.0.obs;

  // UI & HUD Visibility (UHF auto-hiding style)
  final showControls = true.obs;
  final isZapperOpen = false.obs;
  final isInspectorOpen = false.obs;
  final isSidebarOpen = true.obs;
  final isLocked = false.obs;

  // Gesture HUD Indicator (Televizo style)
  final showGestureIndicator = false.obs;
  final gestureIndicatorIcon = Icons.volume_up_rounded.obs;
  final gestureIndicatorText = ''.obs;
  final gestureIndicatorProgress = 0.0.obs;
  Timer? _gestureIndicatorTimer;

  // Aspect Ratio (OTT Navigator style: Fit, Fill, 16:9, 4:3, Stretch)
  final aspectModes = ['Fit', 'Fill', '16:9', '4:3', 'Stretch'];
  final currentAspectMode = 'Fit'.obs;

  // Stream stats (OTT Navigator inspection)
  final videoWidth = 0.obs;
  final videoHeight = 0.obs;
  final isBuffering = false.obs;
  final RxnString lastError = RxnString();
  final isReconnecting = false.obs;
  final reconnectAttempt = 0.obs;

  // Auto-reconnect policy: retry a dead/dropped stream a couple of times
  // before surfacing the error card to the user.
  static const int maxAutoRetries = 2;
  int _autoRetryCount = 0;

  Timer? _timeoutTimer;
  Timer? _hideControlsTimer;
  Timer? _retryTimer;
  Timer? _stallTimer;
  DateTime _lastProgressAt = DateTime.now();
  Duration _lastSeenPosition = Duration.zero;
  StreamSubscription<bool>? _playingSub;
  StreamSubscription<String>? _errorSub;
  StreamSubscription<VideoParams>? _videoParamsSub;
  StreamSubscription<int?>? _widthSub;
  StreamSubscription<int?>? _heightSub;
  StreamSubscription<bool>? _bufferingSub;
  StreamSubscription<double>? _volumeSub;
  StreamSubscription<Duration>? _positionSub;
  bool _useProxyForCurrent = false;

  @override
  void onInit() {
    super.onInit();

    final args = Get.arguments as Map<String, dynamic>? ?? {};
    final channel = args['channel'] as ChannelModel? ??
        ChannelModel(
          id: '0',
          name: 'Live Stream',
          logoUrl: '',
          streamUrl: '',
          group: 'Live',
        );

    final rawPlaylist = args['playlist'];
    if (rawPlaylist is List<ChannelModel>) {
      playlist = rawPlaylist;
    } else if (rawPlaylist is List) {
      playlist = rawPlaylist.whereType<ChannelModel>().toList();
    } else {
      playlist = [channel];
    }

    currentChannel = channel.obs;

    player = Player();
    videoController = VideoController(player);

    _initStreamListeners();
    load(channel);
    startHideControlsTimer();
  }

  void _initStreamListeners() {
    _volumeSub = player.stream.volume.listen((vol) {
      volume.value = vol;
      isMuted.value = vol <= 0.0;
    });
  }

  // CORS proxy for Flutter Web (override with --dart-define=WEB_STREAM_PROXY=<url>)
  static const String _webStreamProxy = String.fromEnvironment(
    'WEB_STREAM_PROXY',
    defaultValue: 'https://vercel-proxy-one-neon.vercel.app',
  );

  String _resolveStreamUrl(String rawUrl) {
    if (!kIsWeb || _webStreamProxy.isEmpty || rawUrl.isEmpty) {
      return rawUrl;
    }
    final isHttp = rawUrl.toLowerCase().startsWith('http://');
    if (!isHttp && !_useProxyForCurrent) {
      return rawUrl;
    }
    final base = _webStreamProxy.endsWith('/')
        ? _webStreamProxy.substring(0, _webStreamProxy.length - 1)
        : _webStreamProxy;
    return '$base/?url=${Uri.encodeComponent(rawUrl)}';
  }

  static bool _isIgnorableWebError(String err) {
    if (!kIsWeb) return false;
    final lower = err.toLowerCase();
    return lower.contains('interrupted by a new load request') ||
        lower.contains('interrupted by a call to pause') ||
        lower.contains('empty src attribute') ||
        lower.contains('the operation was aborted');
  }

  Future<void> load(ChannelModel channel, {bool isAutoRetry = false}) async {
    if (!isAutoRetry) {
      _autoRetryCount = 0;
      reconnectAttempt.value = 0;
      isReconnecting.value = false;
      _useProxyForCurrent = false;
    } else if (kIsWeb && _webStreamProxy.isNotEmpty) {
      // On Web retry, toggle proxy fallback so CORS-blocked HTTPS streams
      // automatically retry through the CORS proxy.
      _useProxyForCurrent = true;
    }

    status.value = PlaybackStatus.loading;
    videoWidth.value = 0;
    videoHeight.value = 0;
    isBuffering.value = true;
    lastError.value = null;
    showControls.value = true;
    startHideControlsTimer();

    if (Get.isRegistered<HistoryController>()) {
      HistoryController.to.recordWatch(channel);
    }

    _timeoutTimer?.cancel();
    _retryTimer?.cancel();
    _playingSub?.cancel();
    _errorSub?.cancel();
    _videoParamsSub?.cancel();
    _widthSub?.cancel();
    _heightSub?.cancel();
    _bufferingSub?.cancel();
    _positionSub?.cancel();
    _stallTimer?.cancel();

    _lastSeenPosition = Duration.zero;
    _lastProgressAt = DateTime.now();

    if (channel.streamUrl.isEmpty) {
      lastError.value = 'No stream URL provided for this channel.';
      status.value = PlaybackStatus.error;
      isReconnecting.value = false;
      return;
    }

    try {
      final resolvedUrl = _resolveStreamUrl(channel.streamUrl);
      debugPrint('[Tivaly Player] Opening: $resolvedUrl');
      await player.open(Media(resolvedUrl), play: true);

      _playingSub = player.stream.playing.listen((playing) {
        isPlaying.value = playing;
        if (playing &&
            (videoWidth.value > 0 || player.state.position > Duration.zero)) {
          _markPlaying();
        }
      });

      _videoParamsSub = player.stream.videoParams.listen((params) {
        if ((params.w ?? 0) > 0) {
          videoWidth.value = params.w!;
          _markPlaying();
        }
        if ((params.h ?? 0) > 0) {
          videoHeight.value = params.h!;
        }
      });

      // media_kit web emits width/height on element.onResize instead of videoParams.
      _widthSub = player.stream.width.listen((w) {
        if ((w ?? 0) > 0) {
          videoWidth.value = w!;
          _markPlaying();
        }
      });

      _heightSub = player.stream.height.listen((h) {
        if ((h ?? 0) > 0) {
          videoHeight.value = h!;
        }
      });

      _bufferingSub = player.stream.buffering.listen((buffering) {
        isBuffering.value = buffering;
        if (!buffering &&
            player.state.playing &&
            (videoWidth.value > 0 || player.state.position > Duration.zero)) {
          _markPlaying();
        }
      });

      _positionSub = player.stream.position.listen((pos) {
        if (pos != _lastSeenPosition) {
          _lastSeenPosition = pos;
          _lastProgressAt = DateTime.now();
          if (pos > Duration.zero && status.value != PlaybackStatus.playing) {
            _markPlaying();
          }
        }
      });

      _errorSub = player.stream.error.listen((err) {
        debugPrint('[Tivaly Player] Error: $err');
        if (_isIgnorableWebError(err)) return;
        // Do not interrupt active playback for non-fatal stream demuxer warnings
        if (videoWidth.value == 0 && player.state.position == Duration.zero) {
          _handleStreamFailure(err);
        }
      });

      // 10-second timeout safeguard: if no video frames/position arrived, retry
      // (up to the auto-retry budget) and then show the fallback card.
      _timeoutTimer = Timer(const Duration(seconds: 10), () {
        if (videoWidth.value == 0 && player.state.position == Duration.zero) {
          _handleStreamFailure('Stream connection timed out.');
        } else {
          _markPlaying();
        }
      });

      // Stall watchdog: live playback should always advance the position clock.
      // If it freezes silently (no error event) we recover automatically.
      _stallTimer = Timer.periodic(const Duration(seconds: 5), (_) {
        if (status.value != PlaybackStatus.playing) return;
        if (!player.state.playing || isBuffering.value) return;
        if (DateTime.now().difference(_lastProgressAt) >
            const Duration(seconds: 20)) {
          _handleStreamFailure(
            'Playback stalled. Reconnecting...',
            force: true,
          );
        }
      });
    } catch (e) {
      _handleStreamFailure(e.toString());
    }
  }

  /// Transitions into the playing state. The HUD hide timer is only restarted
  /// when playback actually (re)starts so stream events cannot pin the
  /// controls on screen forever.
  void _markPlaying() {
    final wasPlaying = status.value == PlaybackStatus.playing;
    status.value = PlaybackStatus.playing;
    isReconnecting.value = false;
    _timeoutTimer?.cancel();
    if (!wasPlaying) {
      isBuffering.value = false;
      startHideControlsTimer();
      if (Get.isRegistered<DeadChannelService>()) {
        DeadChannelService.to.markAlive(currentChannel.value.streamUrl);
      }
    }
  }

  /// Central failure handler: auto-reconnects while the retry budget lasts,
  /// otherwise switches to the error state.
  void _handleStreamFailure(String message, {bool force = false}) {
    lastError.value = message;
    _timeoutTimer?.cancel();
    _stallTimer?.cancel();
    if (!force && player.state.playing && videoWidth.value > 0) return;

    if (_autoRetryCount < maxAutoRetries) {
      _autoRetryCount++;
      reconnectAttempt.value = _autoRetryCount;
      isReconnecting.value = true;
      isBuffering.value = true;
      status.value = PlaybackStatus.loading;
      _retryTimer?.cancel();
      _retryTimer = Timer(const Duration(seconds: 2), () {
        load(currentChannel.value, isAutoRetry: true);
      });
      return;
    }

    isReconnecting.value = false;
    isBuffering.value = false;
    status.value = PlaybackStatus.error;
    showControls.value = true;
    if (Get.isRegistered<DeadChannelService>()) {
      DeadChannelService.to.markDead(currentChannel.value.streamUrl);
    }
  }

  Future<void> switchTo(ChannelModel channel) async {
    if (channel.id == currentChannel.value.id) {
      return;
    }
    currentChannel.value = channel;
    await load(channel);
  }

  void retry() {
    _autoRetryCount = 0;
    reconnectAttempt.value = 0;
    isReconnecting.value = false;
    load(currentChannel.value);
  }

  // Playback Control Actions
  void togglePlayPause() {
    player.playOrPause();
    resetHideControlsTimer();
  }

  void toggleMute() {
    if (isMuted.value) {
      player.setVolume(volume.value > 0 ? volume.value : 100);
      isMuted.value = false;
    } else {
      player.setVolume(0);
      isMuted.value = true;
    }
    resetHideControlsTimer();
  }

  void seekForward([int seconds = 10]) {
    final currentPos = player.state.position;
    player.seek(currentPos + Duration(seconds: seconds));
    _showGesturePill(
      Icons.fast_forward_rounded,
      '+$seconds s',
      1.0,
    );
    resetHideControlsTimer();
  }

  void seekBackward([int seconds = 10]) {
    final currentPos = player.state.position;
    final target = currentPos - Duration(seconds: seconds);
    player.seek(target < Duration.zero ? Duration.zero : target);
    _showGesturePill(
      Icons.fast_rewind_rounded,
      '-$seconds s',
      0.0,
    );
    resetHideControlsTimer();
  }

  // TiviMate-Style Channel Zapping
  void zapNextChannel() {
    final currentIndex =
        playlist.indexWhere((c) => c.id == currentChannel.value.id);
    if (currentIndex != -1 && currentIndex < playlist.length - 1) {
      switchTo(playlist[currentIndex + 1]);
    } else if (playlist.isNotEmpty) {
      switchTo(playlist.first);
    }
  }

  void zapPreviousChannel() {
    final currentIndex =
        playlist.indexWhere((c) => c.id == currentChannel.value.id);
    if (currentIndex > 0) {
      switchTo(playlist[currentIndex - 1]);
    } else if (playlist.isNotEmpty) {
      switchTo(playlist.last);
    }
  }

  // OTT Navigator Aspect Ratio Engine
  void cycleAspectRatio() {
    final currentIndex = aspectModes.indexOf(currentAspectMode.value);
    final nextIndex = (currentIndex + 1) % aspectModes.length;
    currentAspectMode.value = aspectModes[nextIndex];
    _showGesturePill(
      Icons.aspect_ratio_rounded,
      'Aspect: ${currentAspectMode.value}',
      (nextIndex + 1) / aspectModes.length,
    );
    resetHideControlsTimer();
  }

  BoxFit get currentBoxFit {
    switch (currentAspectMode.value) {
      case 'Fill':
        return BoxFit.cover;
      case 'Stretch':
        return BoxFit.fill;
      case 'Fit':
      default:
        return BoxFit.contain;
    }
  }

  // Televizo-Style Gesture Handlers
  void onVerticalDragLeft(double deltaY, double screenHeight) {
    // Left half = Brightness
    final change = -deltaY / (screenHeight * 0.7);
    final newBrightness = (brightness.value + change).clamp(0.1, 1.0);
    brightness.value = newBrightness;
    _showGesturePill(
      newBrightness > 0.5
          ? Icons.brightness_7_rounded
          : Icons.brightness_4_rounded,
      '${(newBrightness * 100).toInt()}%',
      newBrightness,
    );
  }

  void onVerticalDragRight(double deltaY, double screenHeight) {
    // Right half = Volume
    final change = (-deltaY / (screenHeight * 0.7)) * 100;
    final newVol = (volume.value + change).clamp(0.0, 100.0);
    volume.value = newVol;
    player.setVolume(newVol);
    _showGesturePill(
      newVol == 0
          ? Icons.volume_off_rounded
          : (newVol > 50 ? Icons.volume_up_rounded : Icons.volume_down_rounded),
      '${newVol.toInt()}%',
      newVol / 100.0,
    );
  }

  void _showGesturePill(IconData icon, String text, double progress) {
    gestureIndicatorIcon.value = icon;
    gestureIndicatorText.value = text;
    gestureIndicatorProgress.value = progress;
    showGestureIndicator.value = true;

    _gestureIndicatorTimer?.cancel();
    _gestureIndicatorTimer = Timer(const Duration(milliseconds: 1200), () {
      showGestureIndicator.value = false;
    });
  }

  // UHF-Style HUD Auto-Hide
  void toggleControls() {
    showControls.value = !showControls.value;
    if (showControls.value) {
      startHideControlsTimer();
    } else {
      _hideControlsTimer?.cancel();
    }
  }

  void resetHideControlsTimer() {
    showControls.value = true;
    startHideControlsTimer();
  }

  void startHideControlsTimer() {
    _hideControlsTimer?.cancel();
    // While loading / failed, keep the (minimal) top bar reachable. The center
    // play-pause cluster and bottom bar are hidden in those states anyway.
    if (status.value != PlaybackStatus.playing) return;
    _hideControlsTimer = Timer(const Duration(milliseconds: 3500), () {
      if (!isZapperOpen.value && !isInspectorOpen.value && !isLocked.value) {
        showControls.value = false;
      }
    });
  }

  void toggleSidebar() {
    isSidebarOpen.toggle();
    resetHideControlsTimer();
  }

  void toggleZapper() {
    isZapperOpen.value = !isZapperOpen.value;
    if (isZapperOpen.value) {
      showControls.value = true;
      _hideControlsTimer?.cancel();
    } else {
      resetHideControlsTimer();
    }
  }

  void toggleInspector() {
    isInspectorOpen.value = !isInspectorOpen.value;
    if (isInspectorOpen.value) {
      showControls.value = true;
      _hideControlsTimer?.cancel();
    } else {
      resetHideControlsTimer();
    }
  }

  void toggleLock() {
    isLocked.value = !isLocked.value;
    if (isLocked.value) {
      showControls.value = true;
      _hideControlsTimer?.cancel();
      startHideControlsTimer();
    } else {
      resetHideControlsTimer();
    }
  }

  @override
  void onClose() {
    _timeoutTimer?.cancel();
    _hideControlsTimer?.cancel();
    _retryTimer?.cancel();
    _stallTimer?.cancel();
    _gestureIndicatorTimer?.cancel();
    _playingSub?.cancel();
    _errorSub?.cancel();
    _videoParamsSub?.cancel();
    _widthSub?.cancel();
    _heightSub?.cancel();
    _bufferingSub?.cancel();
    _volumeSub?.cancel();
    _positionSub?.cancel();
    player.dispose();
    // Restore the app-wide orientation policy once the player is closed.
    try {
      if (!kIsWeb) {
        SystemChrome.setPreferredOrientations([
          DeviceOrientation.portraitUp,
          DeviceOrientation.landscapeLeft,
          DeviceOrientation.landscapeRight,
        ]);
        SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
      }
    } catch (_) {}
    super.onClose();
  }
}
