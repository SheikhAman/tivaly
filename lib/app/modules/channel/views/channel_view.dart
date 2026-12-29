import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../../app/core/routes/app_routes.dart';
import '../../../../app/core/values/app_colors.dart';
import '../../../../app/core/values/app_sizes.dart';
import '../../../../app/core/values/app_strings.dart';
import '../../../../app/core/widgets/custom_app_bar.dart';
import '../../../../app/core/widgets/empty_state_view.dart';
import '../../../../app/core/widgets/loading_view.dart';
import '../controllers/channel_controller.dart';
import '../widgets/channel_tile.dart';

class ChannelView extends GetView<ChannelController> {
  const ChannelView({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Scaffold(
      appBar: CustomAppBar(
        titleWidget: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              controller.category.emoji,
              style: const TextStyle(fontSize: 22),
            ),
            const SizedBox(width: AppSizes.p8),
            Text(
              controller.category.label,
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh_rounded),
            tooltip: AppStrings.retry.tr,
            onPressed: () => controller.fetch(forceRefresh: true),
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(AppSizes.p12),
            child: Container(
              height: 44,
              decoration: BoxDecoration(
                color: isDark ? AppColors.surfaceDark : AppColors.surfaceLight,
                borderRadius: AppSizes.borderRadiusMd,
                border: Border.all(
                  color: isDark ? AppColors.borderDark : AppColors.borderLight,
                ),
              ),
              child: TextField(
                controller: controller.searchTextController,
                onChanged: controller.search,
                decoration: InputDecoration(
                  hintText: 'Search ${controller.category.label} channels...',
                  prefixIcon:
                      const Icon(Icons.search_rounded, size: AppSizes.iconSm),
                  suffixIcon: Obx(
                    () => controller.searchQuery.value.isNotEmpty
                        ? IconButton(
                            icon: const Icon(Icons.clear_rounded,
                                size: AppSizes.iconSm),
                            onPressed: controller.clearSearch,
                          )
                        : const SizedBox.shrink(),
                  ),
                  border: InputBorder.none,
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: AppSizes.p12,
                    vertical: AppSizes.p10,
                  ),
                ),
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
        return const Center(child: LoadingView(message: 'Loading channels...'));
      }

      if (controller.errorMessage.value != null &&
          controller.allChannels.isEmpty) {
        return EmptyStateView.error(
          title: AppStrings.error.tr,
          subtitle: controller.errorMessage.value ??
              AppStrings.couldNotLoadChannels.tr,
          onAction: () => controller.fetch(forceRefresh: true),
        );
      }

      if (controller.filteredChannels.isEmpty) {
        return EmptyStateView(
          icon: Icons.tv_off_rounded,
          title: AppStrings.noChannelsFound.tr,
          subtitle: 'No channels matching your search.',
          actionText: AppStrings.retry.tr,
          onAction: controller.clearSearch,
        );
      }

      return NotificationListener<ScrollNotification>(
        onNotification: (notification) {
          if (notification.metrics.pixels >=
              notification.metrics.maxScrollExtent - 480) {
            controller.loadMore();
          }
          return false;
        },
        child: RefreshIndicator(
          onRefresh: () => controller.fetch(forceRefresh: true),
          child: LayoutBuilder(
            builder: (context, constraints) {
              final isWide = constraints.maxWidth >= 720;
              final items = controller.visibleChannels;

              if (isWide) {
                final crossAxisCount = constraints.maxWidth >= 1100 ? 3 : 2;
                return GridView.builder(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSizes.p12,
                    vertical: AppSizes.p8,
                  ),
                  gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: crossAxisCount,
                    mainAxisSpacing: 8,
                    crossAxisSpacing: 8,
                    childAspectRatio: 3.2,
                  ),
                  itemCount: items.length,
                  itemBuilder: (context, index) {
                    final channel = items[index];
                    return ChannelTile(
                      channel: channel,
                      onTap: () => Get.toNamed(
                        AppRoutes.player,
                        arguments: {
                          'channel': channel,
                          'playlist': controller.filteredChannels,
                        },
                      ),
                    );
                  },
                );
              }

              return ListView.builder(
                padding: const EdgeInsets.only(bottom: AppSizes.p16),
                itemCount: items.length,
                itemBuilder: (context, index) {
                  final channel = items[index];
                  return ChannelTile(
                    channel: channel,
                    onTap: () => Get.toNamed(
                      AppRoutes.player,
                      arguments: {
                        'channel': channel,
                        'playlist': controller.filteredChannels,
                      },
                    ),
                  );
                },
              );
            },
          ),
        ),
      );
    });
  }
}
