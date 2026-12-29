import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import '../../../../app/core/values/app_colors.dart';
import '../../../../app/core/values/app_sizes.dart';
import '../../../../app/core/widgets/glass_container.dart';
import '../controllers/player_controller.dart';

/// OTT Navigator-inspired technical Stream Inspector modal dialog detailing stream codec,
/// resolution, and diagnostics.
class StreamInspectorSheet extends StatelessWidget {
  final PlayerController controller;

  const StreamInspectorSheet({super.key, required this.controller});

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      if (!controller.isInspectorOpen.value) {
        return const SizedBox.shrink();
      }

      final w = controller.videoWidth.value;
      final h = controller.videoHeight.value;
      final channel = controller.currentChannel.value;

      return Center(
        child: Container(
          constraints: const BoxConstraints(maxWidth: 420),
          margin: const EdgeInsets.symmetric(
            horizontal: AppSizes.p16,
            vertical: AppSizes.p12,
          ),
          child: GlassContainer(
            blur: 24,
            color: AppColors.glassFillDark,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: Colors.white24, width: 1),
            padding: const EdgeInsets.symmetric(
              horizontal: AppSizes.p16,
              vertical: AppSizes.p12,
            ),
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                Row(
                  children: [
                    const Icon(
                      Icons.analytics_outlined,
                      color: AppColors.primary,
                      size: 22,
                    ),
                    const SizedBox(width: 10),
                    const Text(
                      'Stream Inspector',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 17,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const Spacer(),
                    IconButton(
                      icon: const Icon(Icons.close_rounded,
                          color: Colors.white70),
                      tooltip: 'Close',
                      onPressed: controller.toggleInspector,
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                const Divider(color: Colors.white12, height: 1),
                const SizedBox(height: 14),
                _buildRow(
                  'Resolution',
                  w > 0 ? '$w × $h' : 'Detecting stream params...',
                  w >= 1920 ? Colors.greenAccent : Colors.white,
                ),
                _buildRow(
                  'Aspect Mode',
                  controller.currentAspectMode.value,
                  Colors.white,
                ),
                _buildRow(
                  'Volume Level',
                  '${controller.volume.value.toInt()}%',
                  Colors.white,
                ),
                _buildRow(
                  'Buffer Health',
                  controller.isBuffering.value
                      ? 'Buffering...'
                      : 'Healthy (Realtime)',
                  controller.isBuffering.value
                      ? Colors.orangeAccent
                      : Colors.greenAccent,
                ),
                _buildRow(
                  'Protocol / Type',
                  channel.streamUrl.contains('.m3u8')
                      ? 'HLS Stream'
                      : 'Direct Stream',
                  Colors.white,
                ),
                if (kDebugMode) ...[
                  const SizedBox(height: 12),
                  const Text(
                    'Stream Source URL (Debug only):',
                    style: TextStyle(color: Colors.white60, fontSize: 11),
                  ),
                  const SizedBox(height: 6),
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: Colors.white10,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: Text(
                            channel.streamUrl,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              color: Colors.white70,
                              fontSize: 11,
                              fontFamily: 'monospace',
                            ),
                          ),
                        ),
                        IconButton(
                          icon: const Icon(Icons.copy_rounded,
                              color: Colors.white70, size: 16),
                          tooltip: 'Copy URL',
                          onPressed: () {
                            Clipboard.setData(
                                ClipboardData(text: channel.streamUrl));
                            Get.snackbar(
                              'Copied',
                              'Stream URL copied to clipboard',
                              snackPosition: SnackPosition.BOTTOM,
                              backgroundColor: Colors.black87,
                              colorText: Colors.white,
                              duration: const Duration(seconds: 2),
                            );
                          },
                        ),
                      ],
                    ),
                  ),
                ],
              ],
            ),
            ),
          ),
        ),
      );
    });
  }

  Widget _buildRow(String label, String value, Color valueColor) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: const TextStyle(color: Colors.white70, fontSize: 13),
          ),
          Text(
            value,
            style: TextStyle(
              color: valueColor,
              fontSize: 13,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}
