import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../../app/core/values/app_colors.dart';
import '../../../../app/core/widgets/glass_container.dart';
import '../controllers/player_controller.dart';

/// Televizo-inspired touch gesture overlay with dual-zone swipes (brightness/volume)
/// and double-tap seeking. Respects screen lock mode.
class GestureOverlay extends StatelessWidget {
  final PlayerController controller;
  final Widget child;

  const GestureOverlay({
    super.key,
    required this.controller,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final screenWidth = constraints.maxWidth;
        final screenHeight = constraints.maxHeight;

        return Stack(
          fit: StackFit.expand,
          children: [
            // Gesture capture layer
            GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: controller.toggleControls,
              onDoubleTapDown: (details) {
                if (controller.isLocked.value) return;
                final dx = details.localPosition.dx;
                if (dx < screenWidth * 0.4) {
                  controller.seekBackward(10);
                } else if (dx > screenWidth * 0.6) {
                  controller.seekForward(10);
                } else {
                  controller.togglePlayPause();
                }
              },
              onVerticalDragUpdate: (details) {
                if (controller.isLocked.value) return;
                final dx = details.localPosition.dx;
                final dy = details.delta.dy;

                if (dx < screenWidth * 0.5) {
                  controller.onVerticalDragLeft(dy, screenHeight);
                } else {
                  controller.onVerticalDragRight(dy, screenHeight);
                }
              },
              child: child,
            ),

            // Gesture HUD Pill (Brightness / Volume indicator)
            Obx(() {
              if (!controller.showGestureIndicator.value) {
                return const SizedBox.shrink();
              }

              return Center(
                child: GlassContainer(
                  blur: 20,
                  color: AppColors.glassFillDark,
                  borderRadius: BorderRadius.circular(24),
                  padding:
                      const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        controller.gestureIndicatorIcon.value,
                        color: Colors.white,
                        size: 26,
                      ),
                      const SizedBox(width: 12),
                      SizedBox(
                        width: 80,
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(4),
                          child: LinearProgressIndicator(
                            value: controller.gestureIndicatorProgress.value
                                .clamp(0.0, 1.0),
                            minHeight: 6,
                            backgroundColor: Colors.white24,
                            valueColor: const AlwaysStoppedAnimation<Color>(
                                Colors.white),
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Text(
                        controller.gestureIndicatorText.value,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 14,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ),
              );
            }),
          ],
        );
      },
    );
  }
}
