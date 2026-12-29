import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../core/routes/app_routes.dart';
import '../../../core/values/app_colors.dart';
import '../../../core/values/app_sizes.dart';
import '../../../core/values/app_strings.dart';
import '../../../core/values/app_text_styles.dart';
import '../../../core/widgets/custom_app_bar.dart';
import '../../../core/widgets/empty_state_view.dart';
import '../../../core/widgets/loading_view.dart';
import '../../channel/widgets/channel_tile.dart';
import '../controllers/search_controller.dart';

class SearchView extends GetView<AppSearchController> {
  const SearchView({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Scaffold(
      appBar: CustomAppBar(
        showBackButton: false,
        titleWidget: Container(
          height: 42,
          decoration: BoxDecoration(
            color: isDark ? AppColors.surfaceDark : AppColors.surfaceLight,
            borderRadius: AppSizes.borderRadiusMd,
            border: Border.all(
              color: isDark ? AppColors.borderDark : AppColors.borderLight,
            ),
          ),
          child: TextField(
            controller: controller.textEditingController,
            onChanged: controller.onQueryChanged,
            style: AppTextStyles.bodyMedium.copyWith(
              color: isDark
                  ? AppColors.textPrimaryDark
                  : AppColors.textPrimaryLight,
            ),
            decoration: InputDecoration(
              hintText: AppStrings.searchChannels.tr,
              hintStyle: AppTextStyles.bodyMedium.copyWith(
                color: isDark
                    ? AppColors.textSecondaryDark
                    : AppColors.textSecondaryLight,
              ),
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
      body: Obx(() {
        if (controller.isLoading.value) {
          return const LoadingView(message: 'Searching channels...');
        }

        if (!controller.hasSearched.value) {
          return EmptyStateView(
            icon: Icons.search_rounded,
            title: AppStrings.search.tr,
            subtitle: AppStrings.searchChannels.tr,
          );
        }

        if (controller.searchResults.isEmpty) {
          return EmptyStateView(
            icon: Icons.tv_off_rounded,
            title: AppStrings.noChannelsFound.tr,
            subtitle: 'No channels found for "${controller.searchQuery.value}"',
          );
        }

        return LayoutBuilder(
          builder: (context, constraints) {
            final isWide = constraints.maxWidth >= 720;
            final bottomInset = MediaQuery.of(context).padding.bottom;
            final listBottomPadding = isWide ? AppSizes.p8 : (bottomInset + 96);

            if (isWide) {
              final crossAxisCount = constraints.maxWidth >= 1100 ? 3 : 2;
              return GridView.builder(
                padding: EdgeInsets.fromLTRB(
                  AppSizes.p12,
                  AppSizes.p8,
                  AppSizes.p12,
                  listBottomPadding,
                ),
                gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: crossAxisCount,
                  mainAxisSpacing: 8,
                  crossAxisSpacing: 8,
                  childAspectRatio: 3.6,
                ),
                itemCount: controller.searchResults.length,
                itemBuilder: (context, index) {
                  final channel = controller.searchResults[index];
                  return ChannelTile(
                    channel: channel,
                    onTap: () => Get.toNamed(
                      AppRoutes.player,
                      arguments: {
                        'channel': channel,
                        'playlist': controller.searchResults,
                      },
                    ),
                  );
                },
              );
            }

            return ListView.builder(
              padding:
                  EdgeInsets.fromLTRB(0, AppSizes.p8, 0, listBottomPadding),
              itemCount: controller.searchResults.length,
              itemBuilder: (context, index) {
                final channel = controller.searchResults[index];
                return ChannelTile(
                  channel: channel,
                  onTap: () => Get.toNamed(
                    AppRoutes.player,
                    arguments: {
                      'channel': channel,
                      'playlist': controller.searchResults,
                    },
                  ),
                );
              },
            );
          },
        );
      }),
    );
  }
}
