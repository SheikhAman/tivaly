import 'dart:io' show Platform;
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import '../../../../app/core/values/app_colors.dart';
import '../controllers/player_controller.dart';
import '../widgets/favorite_button.dart';
import '../widgets/up_next_list.dart';
import '../widgets/video_player_widget.dart';

class PlayerView extends GetView<PlayerController> {
  const PlayerView({super.key});

  bool get _isDesktop =>
      !kIsWeb && (Platform.isWindows || Platform.isLinux || Platform.isMacOS);

  bool get _isMobile => !kIsWeb && (Platform.isAndroid || Platform.isIOS);

  @override
  Widget build(BuildContext context) {
    return Focus(
      autofocus: true,
      onKeyEvent: (node, event) {
        if (event is KeyDownEvent) {
          final key = event.logicalKey;
          if (key == LogicalKeyboardKey.space) {
            controller.togglePlayPause();
            return KeyEventResult.handled;
          } else if (key == LogicalKeyboardKey.arrowUp) {
            controller.zapPreviousChannel();
            return KeyEventResult.handled;
          } else if (key == LogicalKeyboardKey.arrowDown) {
            controller.zapNextChannel();
            return KeyEventResult.handled;
          } else if (key == LogicalKeyboardKey.arrowRight) {
            controller.seekForward(10);
            return KeyEventResult.handled;
          } else if (key == LogicalKeyboardKey.arrowLeft) {
            controller.seekBackward(10);
            return KeyEventResult.handled;
          } else if (key == LogicalKeyboardKey.keyM) {
            controller.toggleMute();
            return KeyEventResult.handled;
          } else if (key == LogicalKeyboardKey.keyA) {
            controller.cycleAspectRatio();
            return KeyEventResult.handled;
          } else if (key == LogicalKeyboardKey.keyZ) {
            controller.toggleZapper();
            return KeyEventResult.handled;
          } else if (key == LogicalKeyboardKey.keyI) {
            controller.toggleInspector();
            return KeyEventResult.handled;
          } else if (key == LogicalKeyboardKey.keyT ||
              key == LogicalKeyboardKey.keyF) {
            controller.toggleSidebar();
            return KeyEventResult.handled;
          } else if (key == LogicalKeyboardKey.escape) {
            if (controller.isZapperOpen.value) {
              controller.toggleZapper();
              return KeyEventResult.handled;
            }
            if (controller.isInspectorOpen.value) {
              controller.toggleInspector();
              return KeyEventResult.handled;
            }
          }
        }
        return KeyEventResult.ignored;
      },
      child: LayoutBuilder(
        builder: (context, constraints) {
          final isWideScreen = _isDesktop || (!_isMobile && constraints.maxWidth >= 720);

          if (isWideScreen) {
            return _DesktopSplitView(controller: controller);
          }

          return OrientationBuilder(
            builder: (context, orientation) {
              final isLandscape = orientation == Orientation.landscape;
              _updateSystemUi(isLandscape);

              return Scaffold(
                backgroundColor:
                    isLandscape ? Colors.black : AppColors.obsidianBackground,
                body: isLandscape
                    ? _LandscapeView(
                        controller: controller,
                        onToggleFullscreen: _exitFullscreen,
                      )
                    : SafeArea(
                        top: true,
                        bottom: true,
                        child: _PortraitView(
                          controller: controller,
                          onToggleFullscreen: _enterFullscreen,
                        ),
                      ),
              );
            },
          );
        },
      ),
    );
  }

  void _updateSystemUi(bool isLandscape) {
    if (_isDesktop) return;
    try {
      if (isLandscape) {
        SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);
      } else {
        SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
        // The portrait header paints the status bar area with the app's dark
        // surface, so keep the system icons light and the bars transparent.
        SystemChrome.setSystemUIOverlayStyle(
          const SystemUiOverlayStyle(
            statusBarColor: Colors.transparent,
            statusBarIconBrightness: Brightness.light,
            statusBarBrightness: Brightness.dark,
            systemNavigationBarColor: Colors.transparent,
            systemNavigationBarIconBrightness: Brightness.light,
            systemNavigationBarDividerColor: Colors.transparent,
          ),
        );
      }
    } catch (_) {}
  }

  /// Rotate into a true fullscreen landscape theater (portrait -> landscape).
  Future<void> _enterFullscreen() async {
    if (kIsWeb || _isDesktop) return;
    try {
      await SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);
      await SystemChrome.setPreferredOrientations([
        DeviceOrientation.landscapeLeft,
        DeviceOrientation.landscapeRight,
      ]);
    } catch (_) {}
  }

  /// Leave fullscreen and return to the portrait channel browser.
  Future<void> _exitFullscreen() async {
    if (kIsWeb || _isDesktop) return;
    try {
      await SystemChrome.setPreferredOrientations([
        DeviceOrientation.portraitUp,
      ]);
      await SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
    } catch (_) {}
  }
}

class _DesktopSplitView extends StatelessWidget {
  final PlayerController controller;

  const _DesktopSplitView({required this.controller});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.obsidianBackground,
      body: Row(
        children: [
          // Main Video Theater
          Expanded(
            flex: 7,
            child: VideoPlayerWidget(
              controller,
              onToggleFullscreen: controller.toggleSidebar,
            ),
          ),

          // TiviMate-Style Collapsible Side Playlist Inspector (Theater Mode)
          Obx(() {
            if (!controller.isSidebarOpen.value) {
              return const SizedBox.shrink();
            }
            return Container(
              width: 320,
              decoration: const BoxDecoration(
                color: AppColors.obsidianSurface,
                border: Border(
                    left: BorderSide(color: AppColors.glassBorder, width: 1)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Padding(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 16, vertical: 14),
                    child: Row(
                      children: [
                        const Icon(
                          Icons.playlist_play_rounded,
                          color: AppColors.primary,
                          size: 22,
                        ),
                        const SizedBox(width: 8),
                        Text(
                          'Up Next (${controller.playlist.length})',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 15,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const Spacer(),
                        IconButton(
                          icon: const Icon(
                            Icons.arrow_upward_rounded,
                            color: Colors.white60,
                            size: 18,
                          ),
                          tooltip: 'Previous Channel (Up Arrow)',
                          onPressed: controller.zapPreviousChannel,
                        ),
                        IconButton(
                          icon: const Icon(
                            Icons.arrow_downward_rounded,
                            color: Colors.white60,
                            size: 18,
                          ),
                          tooltip: 'Next Channel (Down Arrow)',
                          onPressed: controller.zapNextChannel,
                        ),
                        IconButton(
                          icon: const Icon(
                            Icons.close_rounded,
                            color: Colors.white60,
                            size: 18,
                          ),
                          tooltip: 'Hide Sidebar (T / F)',
                          onPressed: controller.toggleSidebar,
                        ),
                      ],
                    ),
                  ),
                  const Divider(height: 1, color: AppColors.glassBorder),
                  Expanded(child: UpNextList(controller)),
                ],
              ),
            );
          }),
        ],
      ),
    );
  }
}

class _LandscapeView extends StatelessWidget {
  final PlayerController controller;
  final VoidCallback? onToggleFullscreen;

  const _LandscapeView({
    required this.controller,
    this.onToggleFullscreen,
  });

  @override
  Widget build(BuildContext context) {
    return VideoPlayerWidget(
      controller,
      onToggleFullscreen: onToggleFullscreen,
    );
  }
}

/// Portrait experience: a compact now-playing header (inside the safe area),
/// the 16:9 video strip, a persistent action rail, then a Netflix-style
/// Up Next list that fills the rest of the screen.
class _PortraitView extends StatelessWidget {
  final PlayerController controller;
  final VoidCallback? onToggleFullscreen;

  const _PortraitView({
    required this.controller,
    this.onToggleFullscreen,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        _PortraitHeader(controller: controller),
        AspectRatio(
          aspectRatio: 16 / 9,
          child: VideoPlayerWidget(
            controller,
            portrait: true,
            onToggleFullscreen: onToggleFullscreen,
          ),
        ),
        _PortraitControlRail(
          controller: controller,
          onToggleFullscreen: onToggleFullscreen,
        ),
        _PortraitUpNextHeader(controller: controller),
        Expanded(child: UpNextList(controller, portrait: true)),
      ],
    );
  }
}

class _PortraitHeader extends StatelessWidget {
  final PlayerController controller;

  const _PortraitHeader({required this.controller});

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final channel = controller.currentChannel.value;
      final status = controller.status.value;
      final width = controller.videoWidth.value;

      final quality = width >= 1920
          ? '1080p'
          : (width >= 1280 ? '720p' : (width > 0 ? 'SD' : null));

      final (String statusLabel, Color statusColor) = switch (status) {
        PlaybackStatus.playing => ('LIVE', AppColors.liveIndicator),
        PlaybackStatus.loading => ('CONNECTING', AppColors.warning),
        PlaybackStatus.error => ('OFFLINE', AppColors.error),
      };

      return Container(
        decoration: const BoxDecoration(
          color: AppColors.obsidianBackground,
          border: Border(bottom: BorderSide(color: AppColors.glassBorder)),
        ),
        padding: const EdgeInsets.fromLTRB(2, 0, 6, 6),
        child: Row(
          children: [
            IconButton(
              onPressed: Get.back,
              icon: const Icon(
                Icons.arrow_back_ios_new_rounded,
                color: Colors.white,
                size: 19,
              ),
              tooltip: 'Back',
              visualDensity: VisualDensity.compact,
            ),
            ClipRRect(
              borderRadius: BorderRadius.circular(11),
              child: Container(
                width: 40,
                height: 40,
                color: AppColors.obsidianCard,
                padding: const EdgeInsets.all(5),
                child: channel.logoUrl.isNotEmpty
                    ? CachedNetworkImage(
                        imageUrl: channel.logoUrl,
                        fit: BoxFit.contain,
                        errorWidget: (_, __, ___) => const Icon(
                          Icons.live_tv_rounded,
                          color: Colors.white70,
                          size: 20,
                        ),
                      )
                    : const Icon(
                        Icons.live_tv_rounded,
                        color: Colors.white70,
                        size: 20,
                      ),
              ),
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
                      fontSize: 15.5,
                      fontWeight: FontWeight.w700,
                      letterSpacing: -0.2,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 7,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: statusColor.withAlpha(32),
                          borderRadius: BorderRadius.circular(5),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            if (status == PlaybackStatus.playing)
                              Container(
                                width: 5,
                                height: 5,
                                margin: const EdgeInsets.only(right: 5),
                                decoration: BoxDecoration(
                                  color: statusColor,
                                  shape: BoxShape.circle,
                                ),
                              ),
                            Text(
                              statusLabel,
                              style: TextStyle(
                                color: statusColor,
                                fontSize: 9,
                                fontWeight: FontWeight.w800,
                                letterSpacing: 0.7,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 8),
                      Flexible(
                        child: Text(
                          [
                            if (channel.groupLabel.isNotEmpty)
                              channel.groupLabel,
                            if (quality != null) quality,
                          ].join('  •  '),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            color: Colors.white60,
                            fontSize: 12,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            FavoriteButton(controller),
          ],
        ),
      );
    });
  }
}

class _PortraitControlRail extends StatelessWidget {
  final PlayerController controller;
  final VoidCallback? onToggleFullscreen;

  const _PortraitControlRail({
    required this.controller,
    this.onToggleFullscreen,
  });

  @override
  Widget build(BuildContext context) {
    final toggleFullscreen = onToggleFullscreen;
    return Obx(() {
      final isPlaying = controller.isPlaying.value;
      return Container(
        width: double.infinity,
        padding: const EdgeInsets.fromLTRB(16, 10, 12, 2),
        child: SizedBox(
          height: 36,
          child: ListView(
            scrollDirection: Axis.horizontal,
            padding: EdgeInsets.zero,
            children: [
              if (toggleFullscreen != null) ...[
                _PortraitAction(
                  icon: Icons.fullscreen_rounded,
                  label: 'Fullscreen',
                  primary: true,
                  onTap: toggleFullscreen,
                ),
                const SizedBox(width: 8),
              ],
              _PortraitAction(
                icon:
                    isPlaying ? Icons.pause_rounded : Icons.play_arrow_rounded,
                label: isPlaying ? 'Pause' : 'Play',
                onTap: controller.togglePlayPause,
              ),
              const SizedBox(width: 8),
              _PortraitAction(
                icon: Icons.view_sidebar_rounded,
                label: 'Channels',
                onTap: controller.toggleZapper,
              ),
              const SizedBox(width: 8),
              _PortraitAction(
                icon: controller.isLocked.value
                    ? Icons.lock_rounded
                    : Icons.lock_open_rounded,
                label: 'Lock',
                onTap: controller.toggleLock,
              ),
            ],
          ),
        ),
      );
    });
  }
}

class _PortraitUpNextHeader extends StatelessWidget {
  final PlayerController controller;

  const _PortraitUpNextHeader({required this.controller});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 10, 6),
      child: Row(
        children: [
          Container(
            width: 26,
            height: 26,
            decoration: BoxDecoration(
              color: AppColors.primary.withAlpha(34),
              borderRadius: BorderRadius.circular(8),
            ),
            child: const Icon(
              Icons.playlist_play_rounded,
              color: AppColors.primary,
              size: 17,
            ),
          ),
          const SizedBox(width: 9),
          const Text(
            'Up Next',
            style: TextStyle(
              color: Colors.white,
              fontSize: 15,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(width: 7),
          Text(
            '${controller.playlist.length}',
            style: const TextStyle(
              color: Colors.white38,
              fontSize: 12,
              fontWeight: FontWeight.w600,
            ),
          ),
          const Spacer(),
          _PortraitHeaderButton(
            icon: Icons.keyboard_arrow_up_rounded,
            tooltip: 'Previous channel',
            onTap: controller.zapPreviousChannel,
          ),
          _PortraitHeaderButton(
            icon: Icons.keyboard_arrow_down_rounded,
            tooltip: 'Next channel',
            onTap: controller.zapNextChannel,
          ),
        ],
      ),
    );
  }
}

class _PortraitAction extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final bool primary;

  const _PortraitAction({
    required this.icon,
    required this.label,
    required this.onTap,
    this.primary = false,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Container(
        height: 36,
        padding: const EdgeInsets.symmetric(horizontal: 14),
        decoration: BoxDecoration(
          color: primary
              ? AppColors.primary
              : AppColors.obsidianCard.withAlpha(220),
          borderRadius: BorderRadius.circular(18),
          border: Border.all(
            color: primary ? Colors.white24 : AppColors.glassBorder,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, color: Colors.white, size: 17),
            const SizedBox(width: 7),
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

class _PortraitHeaderButton extends StatelessWidget {
  final IconData icon;
  final String tooltip;
  final VoidCallback onTap;

  const _PortraitHeaderButton({
    required this.icon,
    required this.tooltip,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: tooltip,
      child: GestureDetector(
        onTap: onTap,
        behavior: HitTestBehavior.opaque,
        child: Container(
          width: 32,
          height: 32,
          margin: const EdgeInsets.only(left: 4),
          decoration: const BoxDecoration(
            color: Colors.white10,
            shape: BoxShape.circle,
          ),
          child: Icon(icon, color: Colors.white70, size: 20),
        ),
      ),
    );
  }
}
