import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../../app/core/values/app_colors.dart';
import '../../../../app/core/values/app_sizes.dart';
import '../../../../app/core/widgets/glass_container.dart';
import '../../../data/models/channel_model.dart';
import '../controllers/player_controller.dart';
import 'favorite_button.dart';

/// UHF-inspired frosted glass HUD overlay with floating top, center, and bottom
/// controls.
///
/// Two visual modes:
///  * landscape / desktop - the original full floating glass bars.
///  * portrait - a Netflix-style minimal overlay (back + fullscreen only) over
///    a 16:9 video, because the portrait video pane is only ~200dp tall. All
///    metadata and secondary controls live in the scrollable panel below it.
class PlayerHud extends StatelessWidget {
  final PlayerController controller;
  final VoidCallback? onToggleFullscreen;
  final bool portrait;

  const PlayerHud({
    super.key,
    required this.controller,
    this.onToggleFullscreen,
    this.portrait = false,
  });

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final isVisible = controller.showControls.value;
      final isLocked = controller.isLocked.value;
      final channel = controller.currentChannel.value;
      final width = controller.videoWidth.value;
      final isPlaying = controller.isPlaying.value;
      final aspectMode = controller.currentAspectMode.value;
      final isPlaybackActive =
          controller.status.value == PlaybackStatus.playing;

      final qualityLabel = width >= 1920
          ? '1080p'
          : (width >= 1280 ? '720p' : (width > 0 ? 'SD' : null));

      return AnimatedOpacity(
        opacity: isVisible ? 1.0 : 0.0,
        duration: const Duration(milliseconds: 220),
        curve: Curves.easeInOut,
        child: IgnorePointer(
          ignoring: !isVisible,
          child: isLocked
              ? _LockedPill(controller: controller)
              : Stack(
                  children: [
                    // ---------------------------------------------------------
                    // Top gradient scrim (bright text over any video frame)
                    // ---------------------------------------------------------
                    if (portrait)
                      Positioned(
                        top: 0,
                        left: 0,
                        right: 0,
                        height: MediaQuery.paddingOf(context).top + 86,
                        child: IgnorePointer(
                          child: DecoratedBox(
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                begin: Alignment.topCenter,
                                end: Alignment.bottomCenter,
                                colors: [
                                  Colors.black.withAlpha(190),
                                  Colors.black.withAlpha(60),
                                  Colors.transparent,
                                ],
                                stops: const [0.0, 0.55, 1.0],
                              ),
                            ),
                          ),
                        ),
                      )
                    else
                      Positioned.fill(
                        child: IgnorePointer(
                          child: DecoratedBox(
                            decoration: const BoxDecoration(
                              gradient: LinearGradient(
                                begin: Alignment.topCenter,
                                end: Alignment.bottomCenter,
                                colors: [
                                  Colors.black54,
                                  Colors.transparent,
                                  Colors.transparent,
                                  Colors.black87,
                                ],
                                stops: [0.0, 0.25, 0.7, 1.0],
                              ),
                            ),
                          ),
                        ),
                      ),

                    // ---------------------------------------------------------
                    // Top controls (landscape / desktop only - portrait puts
                    // back + fullscreen in the always-visible header/rail)
                    // ---------------------------------------------------------
                    if (!portrait)
                      Positioned(
                        top: AppSizes.p12,
                        left: AppSizes.p12,
                        right: AppSizes.p12,
                        child: SafeArea(
                          top: true,
                          bottom: false,
                          child: _LandscapeTopBar(
                            controller: controller,
                            channel: channel,
                            qualityLabel: qualityLabel,
                          ),
                        ),
                      ),

                    // ---------------------------------------------------------
                    // Center transport controls
                    // ---------------------------------------------------------
                    if (isPlaybackActive)
                      Center(
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            _HudCircleButton(
                              icon: Icons.replay_10_rounded,
                              tooltip: 'Rewind 10s',
                              size: portrait ? 34 : 44,
                              iconSize: portrait ? 18 : 24,
                              onPressed: () => controller.seekBackward(10),
                            ),
                            SizedBox(width: portrait ? 14 : 24),
                            _HudCircleButton(
                              icon: isPlaying
                                  ? Icons.pause_rounded
                                  : Icons.play_arrow_rounded,
                              tooltip: 'Play / Pause (Space)',
                              size: portrait ? 50 : 66,
                              iconSize: portrait ? 28 : 40,
                              primary: true,
                              onPressed: controller.togglePlayPause,
                            ),
                            SizedBox(width: portrait ? 14 : 24),
                            _HudCircleButton(
                              icon: Icons.forward_10_rounded,
                              tooltip: 'Forward 10s',
                              size: portrait ? 34 : 44,
                              iconSize: portrait ? 18 : 24,
                              onPressed: () => controller.seekForward(10),
                            ),
                          ],
                        ),
                      ),

                    // ---------------------------------------------------------
                    // Bottom floating bar (landscape / desktop only - portrait
                    // has a full control panel right below the video)
                    // ---------------------------------------------------------
                    if (isPlaybackActive && !portrait)
                      Positioned(
                        bottom: AppSizes.p12,
                        left: AppSizes.p12,
                        right: AppSizes.p12,
                        child: SafeArea(
                          bottom: true,
                          top: false,
                          child: GlassContainer(
                            blur: 16,
                            color: AppColors.glassFillDark,
                            padding: const EdgeInsets.symmetric(
                                horizontal: 12, vertical: 6),
                            child: LayoutBuilder(
                              builder: (context, bar) {
                                final compact = bar.maxWidth < 430;
                                return Row(
                                  children: [
                                    Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        Container(
                                          width: 8,
                                          height: 8,
                                          decoration: const BoxDecoration(
                                            color: AppColors.liveIndicator,
                                            shape: BoxShape.circle,
                                          ),
                                        ),
                                        const SizedBox(width: 6),
                                        if (!compact)
                                          const Text(
                                            'LIVE',
                                            style: TextStyle(
                                              color: AppColors.liveIndicator,
                                              fontSize: 12,
                                              fontWeight: FontWeight.bold,
                                              letterSpacing: 0.8,
                                            ),
                                          ),
                                      ],
                                    ),
                                    const Spacer(),
                                    _BarChip(
                                      icon: Icons.aspect_ratio_rounded,
                                      label: compact ? null : aspectMode,
                                      onTap: controller.cycleAspectRatio,
                                    ),
                                    const SizedBox(width: 8),
                                    _BarChip(
                                      icon: Icons.view_sidebar_rounded,
                                      label: compact ? null : 'Channels',
                                      onTap: controller.toggleZapper,
                                    ),
                                    const SizedBox(width: 8),
                                    _BarChip(
                                      icon: controller.isLocked.value
                                          ? Icons.lock_rounded
                                          : Icons.lock_open_rounded,
                                      label: null,
                                      onTap: controller.toggleLock,
                                    ),
                                    if (onToggleFullscreen != null) ...[
                                      const SizedBox(width: 6),
                                      IconButton(
                                        icon: Icon(
                                          MediaQuery.of(context).orientation ==
                                                  Orientation.landscape
                                              ? Icons.fullscreen_exit_rounded
                                              : Icons.fullscreen_rounded,
                                          color: Colors.white,
                                        ),
                                        tooltip: 'Fullscreen',
                                        onPressed: onToggleFullscreen,
                                      ),
                                    ],
                                  ],
                                );
                              },
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
        ),
      );
    });
  }
}

/// Landscape top bar: logo, channel name, group, quality and actions.
class _LandscapeTopBar extends StatelessWidget {
  final PlayerController controller;
  final ChannelModel channel;
  final String? qualityLabel;

  const _LandscapeTopBar({
    required this.controller,
    required this.channel,
    required this.qualityLabel,
  });

  @override
  Widget build(BuildContext context) {
    return GlassContainer(
      blur: 16,
      color: AppColors.glassFillDark,
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      child: Row(
        children: [
          IconButton(
            icon: const Icon(Icons.arrow_back_rounded, color: Colors.white),
            tooltip: 'Back',
            onPressed: Get.back,
          ),
          const SizedBox(width: 2),
          if (channel.logoUrl.isNotEmpty)
            ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: Container(
                color: Colors.white10,
                padding: const EdgeInsets.all(3),
                child: CachedNetworkImage(
                  imageUrl: channel.logoUrl,
                  width: 26,
                  height: 26,
                  fit: BoxFit.contain,
                  errorWidget: (_, __, ___) => const Icon(
                    Icons.live_tv_rounded,
                    color: Colors.white70,
                    size: 20,
                  ),
                ),
              ),
            )
          else
            const Icon(
              Icons.live_tv_rounded,
              color: Colors.white70,
              size: 22,
            ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  channel.displayName,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 15,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                if (channel.groupLabel.isNotEmpty)
                  Text(
                    channel.qualityTag.isNotEmpty
                        ? '${channel.groupLabel}  •  ${channel.qualityTag}'
                        : channel.groupLabel,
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
          const SizedBox(width: 8),
          if (qualityLabel != null)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              margin: const EdgeInsets.only(right: 4),
              decoration: BoxDecoration(
                color: AppColors.primary.withAlpha(55),
                borderRadius: BorderRadius.circular(6),
                border: Border.all(
                  color: AppColors.primary.withAlpha(140),
                  width: 1,
                ),
              ),
              child: Text(
                qualityLabel!,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 11,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 0.5,
                ),
              ),
            ),
          IconButton(
            icon: const Icon(Icons.info_outline_rounded, color: Colors.white70),
            tooltip: 'Stream Info (I)',
            onPressed: controller.toggleInspector,
          ),
          FavoriteButton(controller),
        ],
      ),
    );
  }
}

/// Screen lock state: a single unlock pill at the bottom.
class _LockedPill extends StatelessWidget {
  final PlayerController controller;

  const _LockedPill({required this.controller});

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.bottomCenter,
      child: Padding(
        padding: const EdgeInsets.only(bottom: 24),
        child: GlassContainer(
          blur: 16,
          color: AppColors.glassFillDark,
          borderRadius: BorderRadius.circular(28),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          child: GestureDetector(
            onTap: controller.toggleLock,
            behavior: HitTestBehavior.opaque,
            child: const Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.lock_open_rounded, color: Colors.white, size: 20),
                SizedBox(width: 8),
                Text(
                  'Tap to Unlock Screen',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Circular frosted-glass HUD button used on top of the video.
class _HudCircleButton extends StatelessWidget {
  final IconData icon;
  final String tooltip;
  final VoidCallback? onPressed;
  final double size;
  final double iconSize;
  final bool primary;

  const _HudCircleButton({
    required this.icon,
    required this.tooltip,
    required this.onPressed,
    required this.size,
    required this.iconSize,
    this.primary = false,
  });

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: tooltip,
      child: GestureDetector(
        onTap: onPressed,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          width: size,
          height: size,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: primary ? AppColors.primary : Colors.black.withAlpha(115),
            border: Border.all(
              color: primary ? Colors.white38 : Colors.white24,
              width: 1,
            ),
            boxShadow: [
              BoxShadow(
                color: primary
                    ? AppColors.primary.withAlpha(90)
                    : Colors.black.withAlpha(70),
                blurRadius: primary ? 18 : 10,
                spreadRadius: primary ? 2 : 0,
              ),
            ],
          ),
          child: Icon(icon, color: Colors.white, size: iconSize),
        ),
      ),
    );
  }
}

class _BarChip extends StatelessWidget {
  final IconData icon;
  final String? label;
  final VoidCallback onTap;

  const _BarChip({required this.icon, this.label, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        decoration: BoxDecoration(
          color: Colors.white12,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: Colors.white24, width: 1),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, color: Colors.white, size: 16),
            if (label != null) ...[
              const SizedBox(width: 6),
              Text(
                label!,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
