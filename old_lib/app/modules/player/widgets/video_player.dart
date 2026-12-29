import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:media_kit_video/media_kit_video.dart';

import '../controllers/player_controller.dart';

class VideoPlayer extends StatelessWidget {
  const VideoPlayer(this.controller, {super.key});

  final PlayerController controller;

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: [
        Video(
          controller: controller.videoController,
          controls: AdaptiveVideoControls,
        ),

        Obx(() {
          switch (controller.status.value) {
            case PlaybackStatus.loading:
              return const Center(child: CircularProgressIndicator());

            case PlaybackStatus.error:
              return const Align(
                alignment: Alignment.bottomRight,
                child: Padding(
                  padding: EdgeInsets.only(bottom: 16, right: 16),
                  child: Icon(Icons.error_outline, color: Colors.red),
                ),
              );

            case PlaybackStatus.playing:
              return const SizedBox.shrink();
          }
        }),
      ],
    );
  }
}
