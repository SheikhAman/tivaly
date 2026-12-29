import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../core/services/theme_controller.dart';
import '../../../core/values/app_colors.dart';
import '../../../core/values/app_sizes.dart';
import '../../../core/values/app_strings.dart';
import '../../../core/widgets/glass_container.dart';
import '../../favorites/views/favorites_view.dart';
import '../../home/views/home_view.dart';
import '../../search/views/search_view.dart';
import '../../settings/views/settings_view.dart';
import '../controllers/dashboard_controller.dart';

class DashboardView extends GetView<DashboardController> {
  const DashboardView({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final themeController = ThemeController.to;
    final isDark = theme.brightness == Brightness.dark;

    const List<Widget> tabs = [
      HomeView(),
      FavoritesView(showAppBar: true),
      SearchView(),
      SettingsView(),
    ];

    return LayoutBuilder(
      builder: (context, constraints) {
        final isWideScreen = constraints.maxWidth >= 720;
        final isLargeDesktop = constraints.maxWidth >= 1024;

        if (isWideScreen) {
          return Scaffold(
            body: Row(
              children: [
                Obx(
                  () => NavigationRail(
                    extended: isLargeDesktop,
                    minExtendedWidth: 196,
                    selectedIndex: controller.currentIndex.value,
                    onDestinationSelected: controller.changeTabIndex,
                    backgroundColor: isDark
                        ? AppColors.obsidianSurface
                        : theme.colorScheme.surface,
                    indicatorColor: theme.colorScheme.primary.withAlpha(45),
                    leading: Padding(
                      padding: const EdgeInsets.symmetric(
                        vertical: AppSizes.p16,
                        horizontal: AppSizes.p12,
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Container(
                            padding: const EdgeInsets.all(AppSizes.p8),
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                colors: [
                                  theme.colorScheme.primary,
                                  theme.colorScheme.primary.withAlpha(180),
                                ],
                              ),
                              borderRadius: AppSizes.borderRadiusMd,
                              boxShadow: [
                                BoxShadow(
                                  color:
                                      theme.colorScheme.primary.withAlpha(80),
                                  blurRadius: 12,
                                ),
                              ],
                            ),
                            child: const Icon(
                              Icons.live_tv_rounded,
                              color: Colors.white,
                              size: 20,
                            ),
                          ),
                          if (isLargeDesktop) ...[
                            const SizedBox(width: AppSizes.p12),
                            Text(
                              'Tivaly',
                              style: theme.textTheme.titleMedium?.copyWith(
                                fontWeight: FontWeight.w800,
                                letterSpacing: 0.4,
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                    trailing: Expanded(
                      child: Align(
                        alignment: Alignment.bottomCenter,
                        child: Padding(
                          padding: const EdgeInsets.only(bottom: AppSizes.p16),
                          child: IconButton(
                            icon: Icon(
                              themeController.isDarkMode.value
                                  ? Icons.light_mode_rounded
                                  : Icons.dark_mode_rounded,
                            ),
                            tooltip: 'Toggle Theme',
                            onPressed: themeController.toggleTheme,
                          ),
                        ),
                      ),
                    ),
                    destinations: [
                      NavigationRailDestination(
                        icon: const Icon(Icons.home_outlined),
                        selectedIcon: Icon(
                          Icons.home_rounded,
                          color: theme.colorScheme.primary,
                        ),
                        label: Text(AppStrings.categories.tr),
                      ),
                      NavigationRailDestination(
                        icon: const Icon(Icons.favorite_outline_rounded),
                        selectedIcon: Icon(
                          Icons.favorite_rounded,
                          color: theme.colorScheme.primary,
                        ),
                        label: Text(AppStrings.favorites.tr),
                      ),
                      NavigationRailDestination(
                        icon: const Icon(Icons.search_outlined),
                        selectedIcon: Icon(
                          Icons.search_rounded,
                          color: theme.colorScheme.primary,
                        ),
                        label: Text(AppStrings.search.tr),
                      ),
                      NavigationRailDestination(
                        icon: const Icon(Icons.settings_outlined),
                        selectedIcon: Icon(
                          Icons.settings_rounded,
                          color: theme.colorScheme.primary,
                        ),
                        label: Text(AppStrings.settings.tr),
                      ),
                    ],
                  ),
                ),
                const VerticalDivider(thickness: 1, width: 1),
                Expanded(
                  child: Obx(
                    () => IndexedStack(
                      index: controller.currentIndex.value,
                      children: tabs,
                    ),
                  ),
                ),
              ],
            ),
          );
        }

        // Mobile Layout (< 720px) with Floating Pill Bottom Navigation
        return Scaffold(
          extendBody: true,
          body: Obx(
            () => IndexedStack(
              index: controller.currentIndex.value,
              children: tabs,
            ),
          ),
          bottomNavigationBar: SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 12),
              child: GlassContainer(
                blur: 20,
                borderRadius: BorderRadius.circular(32),
                color: isDark
                    ? AppColors.obsidianSurface.withAlpha(230)
                    : Colors.white.withAlpha(235),
                border: Border.all(
                  color: isDark ? AppColors.glassBorder : AppColors.borderLight,
                ),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withAlpha(isDark ? 120 : 25),
                    blurRadius: 20,
                    offset: const Offset(0, 8),
                  ),
                ],
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                child: Obx(() {
                  final idx = controller.currentIndex.value;
                  return Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: [
                      _FloatingNavItem(
                        icon: Icons.home_outlined,
                        activeIcon: Icons.home_rounded,
                        label: AppStrings.home.tr,
                        isSelected: idx == 0,
                        onTap: () => controller.changeTabIndex(0),
                      ),
                      _FloatingNavItem(
                        icon: Icons.favorite_border_rounded,
                        activeIcon: Icons.favorite_rounded,
                        label: AppStrings.favorites.tr,
                        isSelected: idx == 1,
                        onTap: () => controller.changeTabIndex(1),
                      ),
                      _FloatingNavItem(
                        icon: Icons.search_rounded,
                        activeIcon: Icons.search_rounded,
                        label: AppStrings.search.tr,
                        isSelected: idx == 2,
                        onTap: () => controller.changeTabIndex(2),
                      ),
                      _FloatingNavItem(
                        icon: Icons.settings_outlined,
                        activeIcon: Icons.settings_rounded,
                        label: AppStrings.settings.tr,
                        isSelected: idx == 3,
                        onTap: () => controller.changeTabIndex(3),
                      ),
                    ],
                  );
                }),
              ),
            ),
          ),
        );
      },
    );
  }
}

class _FloatingNavItem extends StatelessWidget {
  final IconData icon;
  final IconData activeIcon;
  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  const _FloatingNavItem({
    required this.icon,
    required this.activeIcon,
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Tooltip(
      message: label,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(24),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 220),
          curve: Curves.easeOutCubic,
          padding: EdgeInsets.symmetric(
            horizontal: isSelected ? 16 : 12,
            vertical: 10,
          ),
          decoration: BoxDecoration(
            color: isSelected ? theme.colorScheme.primary : Colors.transparent,
            borderRadius: BorderRadius.circular(24),
            boxShadow: isSelected
                ? [
                    BoxShadow(
                      color: theme.colorScheme.primary.withAlpha(90),
                      blurRadius: 12,
                      offset: const Offset(0, 3),
                    ),
                  ]
                : null,
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                isSelected ? activeIcon : icon,
                size: 22,
                color: isSelected
                    ? Colors.white
                    : (isDark ? Colors.white60 : Colors.black54),
              ),
              if (isSelected) ...[
                const SizedBox(width: 6),
                Text(
                  label,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
