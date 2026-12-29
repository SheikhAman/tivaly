import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';

import '../controllers/player_controller.dart';
import '../widgets/favorite_button.dart';
import '../widgets/up_next_list.dart';
import '../widgets/video_player.dart';

class PlayerView extends GetView<PlayerController> {
  const PlayerView({super.key});

  @override
  Widget build(BuildContext context) {
    return OrientationBuilder(
      builder: (context, orientation) {
        final isLandscape = orientation == Orientation.landscape;

        _updateSystemUi(isLandscape);

        return Scaffold(
          backgroundColor: Colors.black,
          body: SafeArea(
            top: !isLandscape,
            bottom: !isLandscape,
            child: isLandscape
                ? _LandscapeView(controller)
                : _PortraitView(controller),
          ),
        );
      },
    );
  }

  void _updateSystemUi(bool isLandscape) {
    if (isLandscape) {
      SystemChrome.setEnabledSystemUIMode(SystemUiMode.manual, overlays: []);
    } else {
      SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
    }
  }
}

class _LandscapeView extends StatelessWidget {
  const _LandscapeView(this.controller);

  final PlayerController controller;

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        Positioned.fill(child: VideoPlayer(controller)),

        Positioned(
          top: 8,
          left: 8,
          child: IconButton(
            onPressed: Get.back,
            icon: const Icon(Icons.arrow_back, color: Colors.white),
          ),
        ),

        Positioned(top: 8, right: 8, child: FavoriteButton(controller)),
      ],
    );
  }
}

class _PortraitView extends StatelessWidget {
  const _PortraitView(this.controller);

  final PlayerController controller;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        AspectRatio(
          aspectRatio: 16 / 9,
          child: Stack(
            children: [
              Positioned.fill(child: VideoPlayer(controller)),

              Positioned(
                top: 8,
                left: 8,
                child: IconButton(
                  onPressed: Get.back,
                  icon: const Icon(Icons.arrow_back, color: Colors.white),
                ),
              ),

              Positioned(top: 8, right: 8, child: FavoriteButton(controller)),
            ],
          ),
        ),

        Padding(
          padding: const EdgeInsets.all(16),
          child: Obx(
            () => Text(
              controller.currentChannel.value.name,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 18,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ),

        Expanded(child: UpNextList(controller)),
      ],
    );
  }
}
