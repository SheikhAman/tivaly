import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../../app/core/routes/app_routes.dart';
import '../../../../app/core/values/app_colors.dart';
import '../../../../app/core/values/app_sizes.dart';
import '../../../../app/core/values/app_strings.dart';
import '../../../../app/core/widgets/custom_app_bar.dart';
import '../controllers/home_controller.dart';
import '../widgets/category_card.dart';
import '../widgets/continue_watching_rail.dart';
import '../widgets/hero_banner.dart';

class HomeView extends GetView<HomeController> {
  const HomeView({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Scaffold(
      appBar: CustomAppBar(
        showBackButton: false,
        title: AppStrings.appName.tr,
        actions: [
          IconButton(
            icon: const Icon(Icons.playlist_add_rounded),
            tooltip: 'Add a playlist',
            onPressed: () => _showAddPlaylistDialog(context),
          ),
        ],
      ),
      body: Obx(() {
        final isOnline = controller.isOnline.value;
        final visibleCats = controller.visibleCategories;
        final activeFilter = controller.selectedFilterKey.value;

        return CustomScrollView(
          slivers: [
            if (!isOnline)
              SliverToBoxAdapter(
                child: Container(
                  color: Colors.orange.shade800,
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(
                    vertical: 6,
                    horizontal: AppSizes.p16,
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(Icons.wifi_off_rounded,
                          color: Colors.white, size: 16),
                      const SizedBox(width: 8),
                      Flexible(
                        child: Text(
                          AppStrings.offlineBanner.tr,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 12,
                            fontWeight: FontWeight.w500,
                          ),
                          textAlign: TextAlign.center,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            const SliverToBoxAdapter(
              child: HeroBanner(),
            ),

            // Horizontal Filter Chips (inspired by modern OTT UIs)
            SliverToBoxAdapter(
              child: SizedBox(
                height: 44,
                child: ListView(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: AppSizes.p16),
                  children: [
                    _FilterChipPill(
                      label: 'All',
                      isSelected: activeFilter == 'all',
                      onTap: () => controller.setFilter('all'),
                    ),
                    ...controller.categories.map(
                      (cat) => _FilterChipPill(
                        label: cat.label,
                        isSelected: activeFilter == cat.key,
                        onTap: () => controller.setFilter(cat.key),
                      ),
                    ),
                    if (controller.customPlaylists.isNotEmpty)
                      _FilterChipPill(
                        label: 'My Playlists',
                        isSelected: activeFilter == 'custom',
                        onTap: () => controller.setFilter('custom'),
                      ),
                  ],
                ),
              ),
            ),

            // Continue Watching Horizontal Rail
            const SliverToBoxAdapter(
              child: ContinueWatchingRail(),
            ),

            SliverPadding(
              padding: const EdgeInsets.symmetric(horizontal: AppSizes.p16),
              sliver: SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.only(
                      bottom: AppSizes.p12, top: AppSizes.p4),
                  child: Row(
                    children: [
                      Icon(
                        Icons.grid_view_rounded,
                        size: 18,
                        color: theme.colorScheme.primary,
                      ),
                      const SizedBox(width: 8),
                      Text(
                        'Browse Categories',
                        style: theme.textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.w700,
                          letterSpacing: 0.4,
                        ),
                      ),
                      const Spacer(),
                      TextButton.icon(
                        onPressed: () => _showAddPlaylistDialog(context),
                        icon: const Icon(Icons.add_rounded, size: 16),
                        label: const Text(
                          'Add Playlist',
                          style: TextStyle(fontSize: 12),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),

            if (visibleCats.isEmpty)
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.all(AppSizes.p32),
                  child: Center(
                    child: Text(
                      'No playlists in this filter yet.',
                      style: TextStyle(
                        color: isDark ? Colors.white54 : Colors.black54,
                      ),
                    ),
                  ),
                ),
              )
            else
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(
                  AppSizes.p16,
                  0,
                  AppSizes.p16,
                  AppSizes.p32 +
                      96, // Extra bottom clearance for floating pill nav
                ),
                sliver: SliverLayoutBuilder(
                  builder: (context, constraints) {
                    final int crossAxisCount =
                        constraints.crossAxisExtent >= 1100
                            ? 4
                            : (constraints.crossAxisExtent >= 650 ? 3 : 2);

                    return SliverGrid(
                      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: crossAxisCount,
                        mainAxisSpacing: 10,
                        crossAxisSpacing: 10,
                        mainAxisExtent: 74,
                      ),
                      delegate: SliverChildBuilderDelegate(
                        (context, index) {
                          final category = visibleCats[index];
                          return CategoryCard(
                            category: category,
                            onTap: () => Get.toNamed(
                              AppRoutes.channel,
                              arguments: category,
                            ),
                          );
                        },
                        childCount: visibleCats.length,
                      ),
                    );
                  },
                ),
              ),
          ],
        );
      }),
    );
  }

  void _showAddPlaylistDialog(BuildContext context) {
    final nameCtrl = TextEditingController();
    final urlCtrl = TextEditingController();
    String? nameError;
    String? urlError;

    Get.dialog(
      StatefulBuilder(
        builder: (context, setDialogState) {
          return AlertDialog(
            title: const Text('Add a Playlist'),
            content: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  TextField(
                    controller: nameCtrl,
                    onChanged: (_) {
                      if (nameError != null) {
                        setDialogState(() => nameError = null);
                      }
                    },
                    decoration: InputDecoration(
                      labelText: 'Playlist Name',
                      hintText: 'e.g. My Movies',
                      errorText: nameError,
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: urlCtrl,
                    keyboardType: TextInputType.url,
                    onChanged: (_) {
                      if (urlError != null) {
                        setDialogState(() => urlError = null);
                      }
                    },
                    decoration: InputDecoration(
                      labelText: 'Playlist Link',
                      hintText: 'https://example.com/playlist.m3u',
                      errorText: urlError,
                    ),
                  ),
                  const SizedBox(height: 10),
                  const Text(
                    'Popular packs (India, Pakistan, UK, USA, Documentary, '
                    'Animation) are already on your Home screen. Paste your '
                    'own link here (starting with http:// or https://) to add '
                    'more.',
                    style: TextStyle(fontSize: 11.5, height: 1.35),
                  ),
                ],
              ),
            ),
            actions: [
              TextButton(
                onPressed: Get.back,
                child: const Text('Cancel'),
              ),
              ElevatedButton(
                onPressed: () async {
                  final label = nameCtrl.text.trim();
                  final url = urlCtrl.text.trim();
                  final parsed = Uri.tryParse(url);
                  final validUrl = parsed != null &&
                      (parsed.scheme == 'http' || parsed.scheme == 'https') &&
                      parsed.host.isNotEmpty;

                  if (label.isEmpty || !validUrl) {
                    setDialogState(() {
                      nameError = label.isEmpty
                          ? 'Please enter a playlist name.'
                          : null;
                      urlError = !validUrl
                          ? 'Enter a valid URL starting with http:// or https://'
                          : null;
                    });
                    return;
                  }
                  await controller.addCustomPlaylist(label, url);
                  Get.back();
                  Get.snackbar(
                    'Playlist Added',
                    '$label is now available in your categories.',
                    snackPosition: SnackPosition.TOP,
                    maxWidth: 420,
                    margin: const EdgeInsets.all(16),
                    borderRadius: 12,
                  );
                },
                child: const Text('Save'),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _FilterChipPill extends StatelessWidget {
  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  const _FilterChipPill({
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Padding(
      padding: const EdgeInsets.only(right: 8, top: 4, bottom: 4),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(20),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
          decoration: BoxDecoration(
            color: isSelected
                ? theme.colorScheme.primary
                : (isDark ? AppColors.obsidianCard : AppColors.surfaceLight),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: isSelected
                  ? theme.colorScheme.primary
                  : (isDark ? AppColors.glassBorder : AppColors.borderLight),
            ),
          ),
          child: Center(
            child: Text(
              label,
              style: TextStyle(
                fontSize: 12,
                fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                color: isSelected
                    ? Colors.white
                    : (isDark ? Colors.white70 : Colors.black87),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
