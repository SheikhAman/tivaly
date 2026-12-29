import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../routes/app_pages.dart';
import '../controllers/channel_controller.dart';
import '../widgets/channel_tile.dart';

class ChannelView extends GetView<ChannelController> {
  const ChannelView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('${controller.category.emoji}  ${controller.category.label}'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () => controller.fetch(forceRefresh: true),
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(12),
            child: TextField(
              controller: controller.searchTextController,
              onChanged: controller.search,
              decoration: InputDecoration(
                hintText: 'Search ${controller.category.label} channels',
                prefixIcon: const Icon(Icons.search),
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                isDense: true,
              ),
            ),
          ),
          Expanded(child: _buildBody()),
        ],
      ),
    );
  }

  Widget _buildBody() {
    return Obx(() {
      if (controller.isLoading.value) {
        return const Center(child: CircularProgressIndicator());
      }
      if (controller.errorMessage.value != null && controller.allChannels.isEmpty) {
        return Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.wifi_off, size: 40),
              const SizedBox(height: 8),
              Text(controller.errorMessage.value!, textAlign: TextAlign.center),
              const SizedBox(height: 12),
              ElevatedButton(
                onPressed: () => controller.fetch(forceRefresh: true),
                child: const Text('Retry'),
              ),
            ],
          ),
        );
      }
      if (controller.filteredChannels.isEmpty) {
        return const Center(child: Text('No channels found'));
      }
      return RefreshIndicator(
        onRefresh: () => controller.fetch(forceRefresh: true),
        child: ListView.builder(
          itemCount: controller.filteredChannels.length,
          itemBuilder: (context, index) {
            final channel = controller.filteredChannels[index];
            return ChannelTile(
              channel: channel,
              onTap: () => Get.toNamed(
                Routes.PLAYER,
                arguments: {
                  'channel': channel,
                  'playlist': controller.filteredChannels,
                },
              ),
            );
          },
        ),
      );
    });
  }
}
