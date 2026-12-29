import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../../app/core/routes/app_routes.dart';
import '../../../../app/core/values/app_sizes.dart';
import '../../../../app/core/values/app_strings.dart';
import '../../../../app/core/widgets/custom_app_bar.dart';
import '../../../../app/core/widgets/empty_state_view.dart';
import '../../channel/widgets/channel_tile.dart';
import '../controllers/favorite_controller.dart';

class FavoritesView extends GetView<FavoriteController> {
  final bool showAppBar;

  const FavoritesView({super.key, this.showAppBar = false});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: showAppBar
          ? CustomAppBar(
              title: AppStrings.favorites.tr,
              showBackButton: false,
            )
          : null,
      body: Obx(() {
        final favorites = controller.favorites;
        if (favorites.isEmpty) {
          return EmptyStateView(
            icon: Icons.favorite_border_rounded,
            title: AppStrings.favorites.tr,
            subtitle: AppStrings.noFavoritesYet.tr,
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
                  childAspectRatio: 3.2,
                ),
                itemCount: favorites.length,
                itemBuilder: (context, index) {
                  final channel = favorites[index];
                  return ChannelTile(
                    channel: channel,
                    onTap: () => Get.toNamed(
                      AppRoutes.player,
                      arguments: {
                        'channel': channel,
                        'playlist': favorites,
                      },
                    ),
                  );
                },
              );
            }

            return ListView.builder(
              padding:
                  EdgeInsets.fromLTRB(0, AppSizes.p8, 0, listBottomPadding),
              itemCount: favorites.length,
              itemBuilder: (context, index) {
                final channel = favorites[index];
                return ChannelTile(
                  channel: channel,
                  onTap: () => Get.toNamed(
                    AppRoutes.player,
                    arguments: {
                      'channel': channel,
                      'playlist': favorites,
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
