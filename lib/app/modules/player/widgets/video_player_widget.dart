import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:loading_animation_widget/loading_animation_widget.dart';
import 'package:media_kit_video/media_kit_video.dart';
import '../../../../app/core/values/app_colors.dart';
import '../../../../app/core/widgets/glass_container.dart';
import '../controllers/player_controller.dart';
import 'channel_zapper_sheet.dart';
import 'gesture_overlay.dart';
import 'player_hud.dart';
import 'stream_inspector_sheet.dart';

class VideoPlayerWidget extends StatelessWidget {
  final PlayerController controller;
  final VoidCallback? onToggleFullscreen;

  /// Portrait mode: the video is a small 16:9 strip, so the HUD switches to a
  /// minimal Netflix-style overlay and the empty/error states use a compact
  /// single-line layout that never overflows.
  final bool portrait;

  const VideoPlayerWidget(
    this.controller, {
    super.key,
    this.onToggleFullscreen,
    this.portrait = false,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      color: AppColors.obsidianBackground,
      child: Stack(
        fit: StackFit.expand,
        children: [
          // Native Video Layer with reactive aspect ratio fit
          GestureOverlay(
            controller: controller,
            child: Obx(
              () => Video(
                controller: controller.videoController,
                controls: NoVideoControls,
                fit: controller.currentBoxFit,
              ),
            ),
          ),

          // Loading / reconnecting hero (shown while connecting / before frame)
          Obx(() {
            final hasVideoFrames = controller.videoWidth.value > 0;
            final isLoading =
                controller.status.value == PlaybackStatus.loading &&
                    !hasVideoFrames;

            if (isLoading) {
              return _ModernStreamLoader(
                controller: controller,
                compact: portrait,
              );
            }

            // Rebuffering floating pill when video already has frames
            if (hasVideoFrames &&
                controller.status.value == PlaybackStatus.playing &&
                controller.isBuffering.value) {
              return Align(
                alignment: Alignment.topCenter,
                child: Padding(
                  padding: EdgeInsets.only(top: portrait ? 54 : 76),
                  child: GlassContainer(
                    blur: 16,
                    color: AppColors.glassFillDark,
                    borderRadius: BorderRadius.circular(24),
                    padding:
                        const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        LoadingAnimationWidget.threeArchedCircle(
                          color: AppColors.primary,
                          size: 16,
                        ),
                        const SizedBox(width: 8),
                        const Text(
                          'Buffering stream...',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            }

            return const SizedBox.shrink();
          }),

          // Smart Fallback Card (Error / Offline / Browser CORS Block)
          Obx(() {
            final hasVideoFrames = controller.videoWidth.value > 0;
            if (!hasVideoFrames &&
                controller.status.value == PlaybackStatus.error) {
              return _StreamFallbackCard(
                controller: controller,
                compact: portrait,
              );
            }
            return const SizedBox.shrink();
          }),

          // UHF-Inspired Frosted Glass Player HUD
          PlayerHud(
            controller: controller,
            onToggleFullscreen: onToggleFullscreen,
            portrait: portrait,
          ),

          // TiviMate-Inspired Slide-Over Channel Zapper
          ChannelZapperSheet(controller: controller),

          // OTT Navigator-Inspired Stream Specs Inspector
          StreamInspectorSheet(controller: controller),
        ],
      ),
    );
  }
}

class _ModernStreamLoader extends StatelessWidget {
  final PlayerController controller;
  final bool compact;

  const _ModernStreamLoader({
    required this.controller,
    required this.compact,
  });

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final channel = controller.currentChannel.value;
      final reconnecting = controller.isReconnecting.value;
      final statusLabel = reconnecting
          ? 'Still trying to connect…'
          : 'Loading channel…';

      return DecoratedBox(
        decoration: BoxDecoration(
          gradient: RadialGradient(
            center: Alignment.center,
            radius: 1.0,
            colors: [
              AppColors.primary.withAlpha(30),
              AppColors.obsidianBackground,
            ],
          ),
        ),
        child: LayoutBuilder(
          builder: (context, constraints) {
            // Very small pane (portrait phone): single compact row.
            if (compact || constraints.maxHeight < 190) {
              return _CompactLoader(
                channelName: channel.displayName,
                statusLabel: statusLabel,
              );
            }

            return Center(
              child: GlassContainer(
                blur: 20,
                color: AppColors.glassFillDark,
                borderRadius: BorderRadius.circular(22),
                padding: const EdgeInsets.symmetric(
                  horizontal: 26,
                  vertical: 20,
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Stack(
                      alignment: Alignment.center,
                      children: [
                        LoadingAnimationWidget.threeArchedCircle(
                          color: AppColors.primary,
                          size: 66,
                        ),
                        ClipRRect(
                          borderRadius: BorderRadius.circular(14),
                          child: Container(
                            width: 46,
                            height: 46,
                            color: Colors.white10,
                            padding: const EdgeInsets.all(5),
                            child: _ChannelLogo(url: channel.logoUrl, size: 36),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Text(
                      channel.displayName,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      statusLabel,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        color: Colors.white60,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      );
    });
  }
}

/// Compact horizontal loader used in the portrait video strip.
class _CompactLoader extends StatelessWidget {
  final String channelName;
  final String statusLabel;

  const _CompactLoader({
    required this.channelName,
    required this.statusLabel,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          LoadingAnimationWidget.threeArchedCircle(
            color: AppColors.primary,
            size: 28,
          ),
          const SizedBox(width: 12),
          Flexible(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  channelName,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  statusLabel,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: Colors.white60,
                    fontSize: 11,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _StreamFallbackCard extends StatelessWidget {
  final PlayerController controller;
  final bool compact;

  const _StreamFallbackCard({
    required this.controller,
    required this.compact,
  });

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final channel = controller.currentChannel.value;

      return DecoratedBox(
        decoration: BoxDecoration(
          gradient: RadialGradient(
            center: Alignment.center,
            radius: 1.0,
            colors: [
              AppColors.error.withAlpha(28),
              AppColors.obsidianBackground,
            ],
          ),
        ),
        child: LayoutBuilder(
          builder: (context, constraints) {
            final tight = compact || constraints.maxHeight < 230;

            if (tight) {
              return Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(
                          Icons.wifi_off_rounded,
                          color: AppColors.error,
                          size: 16,
                        ),
                        const SizedBox(width: 7),
                        Flexible(
                          child: Text(
                            '${channel.displayName} is unavailable',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 13,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        _ErrorAction(
                          label: 'Retry',
                          icon: Icons.refresh_rounded,
                          filled: true,
                          onTap: controller.retry,
                        ),
                        if (controller.playlist.length > 1) ...[
                          const SizedBox(width: 10),
                          _ErrorAction(
                            label: 'Next',
                            icon: Icons.skip_next_rounded,
                            filled: false,
                            onTap: controller.zapNextChannel,
                          ),
                        ],
                      ],
                    ),
                  ],
                ),
              );
            }

            return Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 420),
                child: GlassContainer(
                  blur: 20,
                  color: AppColors.glassFillDark,
                  borderRadius: BorderRadius.circular(22),
                  padding:
                      const EdgeInsets.symmetric(horizontal: 22, vertical: 18),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: AppColors.error.withAlpha(30),
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(
                          Icons.wifi_off_rounded,
                          color: AppColors.error,
                          size: 26,
                        ),
                      ),
                      const SizedBox(height: 10),
                      Text(
                        'Unable to play ${channel.displayName}',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 5),
                      Text(
                        kIsWeb
                            ? 'This channel isn\'t available in your browser right now. Try another channel or watch in the app.'
                            : 'This channel is temporarily unavailable. Please try again or switch to another channel.',
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          color: Colors.white54,
                          fontSize: 12,
                          height: 1.35,
                        ),
                      ),
                      const SizedBox(height: 14),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        alignment: WrapAlignment.center,
                        children: [
                          _ErrorAction(
                            label: 'Retry',
                            icon: Icons.refresh_rounded,
                            filled: true,
                            onTap: controller.retry,
                          ),
                          if (controller.playlist.length > 1)
                            _ErrorAction(
                              label: 'Next channel',
                              icon: Icons.skip_next_rounded,
                              filled: false,
                              onTap: controller.zapNextChannel,
                            ),
                          GestureDetector(
                            onTap: () {
                              Clipboard.setData(
                                  ClipboardData(text: channel.streamUrl));
                              Get.snackbar(
                                'URL Copied',
                                'Open it in VLC or an external player if needed.',
                                snackPosition: SnackPosition.BOTTOM,
                                backgroundColor: Colors.black87,
                                colorText: Colors.white,
                              );
                            },
                            child: Container(
                              height: 36,
                              width: 36,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                border: Border.all(color: Colors.white24),
                              ),
                              child: const Icon(
                                Icons.content_copy_rounded,
                                color: Colors.white60,
                                size: 17,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        ),
      );
    });
  }
}

class _ErrorAction extends StatelessWidget {
  final String label;
  final IconData icon;
  final bool filled;
  final VoidCallback onTap;

  const _ErrorAction({
    required this.label,
    required this.icon,
    required this.filled,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Container(
        height: 34,
        padding: const EdgeInsets.symmetric(horizontal: 14),
        decoration: BoxDecoration(
          color: filled ? AppColors.primary : Colors.transparent,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(
            color: filled ? AppColors.primary : Colors.white24,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, color: Colors.white, size: 16),
            const SizedBox(width: 6),
            Text(
              label,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 12.5,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ChannelLogo extends StatelessWidget {
  final String url;
  final double size;

  const _ChannelLogo({required this.url, required this.size});

  @override
  Widget build(BuildContext context) {
    if (url.isEmpty) {
      return Icon(
        Icons.live_tv_rounded,
        color: Colors.white70,
        size: size * 0.6,
      );
    }
    return CachedNetworkImage(
      imageUrl: url,
      fit: BoxFit.contain,
      errorWidget: (_, __, ___) => Icon(
        Icons.live_tv_rounded,
        color: Colors.white70,
        size: size * 0.6,
      ),
    );
  }
}
