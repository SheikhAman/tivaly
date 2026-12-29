import 'dart:async';

import 'package:get/get.dart';
import 'package:media_kit/media_kit.dart';
import 'package:media_kit_video/media_kit_video.dart';

import '../../../data/models/channel.dart';

enum PlaybackStatus { loading, playing, error }

/// Owns playback: the Player/VideoController instances, the current
/// channel, and load/switch logic. Deliberately has no knowledge of
/// orientation or fullscreen chrome — that's presentation state and stays
/// in PlayerView.
class PlayerController extends GetxController {
  late final Player player;
  late final VideoController videoController;

  late final List<Channel> playlist;
  late final Rx<Channel> currentChannel;

  final status = PlaybackStatus.loading.obs;

  Timer? _timeoutTimer;
  StreamSubscription<bool>? _playingSub;
  StreamSubscription<String>? _errorSub;

  @override
  void onInit() {
    super.onInit();

    final args = Get.arguments as Map<String, dynamic>;

    final channel = args['channel'] as Channel;

    playlist = (args['playlist'] as List<Channel>?) ?? const <Channel>[];

    currentChannel = channel.obs;

    player = Player();

    videoController = VideoController(player);

    load(channel);
  }

  Future<void> load(Channel channel) async {
    status.value = PlaybackStatus.loading;

    _timeoutTimer?.cancel();
    _playingSub?.cancel();
    _errorSub?.cancel();

    try {
      await player.open(Media(channel.streamUrl), play: true);

      _playingSub = player.stream.playing.listen((playing) {
        if (!playing) return;

        status.value = PlaybackStatus.playing;

        _timeoutTimer?.cancel();
      });

      _errorSub = player.stream.error.listen((_) {
        status.value = PlaybackStatus.error;
      });

      _timeoutTimer = Timer(const Duration(seconds: 15), () {
        if (status.value == PlaybackStatus.loading) {
          status.value = PlaybackStatus.error;
        }
      });
    } catch (_) {
      status.value = PlaybackStatus.error;
    }
  }

  Future<void> switchTo(Channel channel) async {
    if (channel.id == currentChannel.value.id) {
      return;
    }

    currentChannel.value = channel;

    await load(channel);
  }

  @override
  void onClose() {
    _timeoutTimer?.cancel();

    _playingSub?.cancel();
    _errorSub?.cancel();

    player.dispose();

    super.onClose();
  }
}
