import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../core/utils/app_snackbar.dart';
import '../../../core/values/app_colors.dart';
import '../../../core/values/app_sizes.dart';
import '../../../core/values/app_strings.dart';
import '../../../core/values/app_text_styles.dart';
import '../../../core/widgets/custom_app_bar.dart';
import '../../../data/models/category_model.dart';
import '../../../data/providers/iptv_provider.dart';
import '../../home/controllers/home_controller.dart';
import '../controllers/settings_controller.dart';

class SettingsView extends GetView<SettingsController> {
  const SettingsView({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Scaffold(
      appBar: CustomAppBar(
        title: AppStrings.settings.tr,
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 720),
          child: ListView(
            padding: EdgeInsets.fromLTRB(
              AppSizes.p20,
              AppSizes.p20,
              AppSizes.p20,
              AppSizes.p20 + MediaQuery.of(context).padding.bottom + 96,
            ),
            children: [
              // Section: Appearance
              Text(
                AppStrings.appearance.tr,
                style: AppTextStyles.label.copyWith(
                  color: theme.colorScheme.primary,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: AppSizes.p12),

              Card(
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: AppSizes.borderRadiusMd,
                  side: BorderSide(
                    color: isDark
                        ? const Color(0xFF2C2C2C)
                        : const Color(0xFFE5E7EB),
                  ),
                ),
                child: Column(
                  children: [
                    // Dark Mode Switch
                    Obx(
                      () => SwitchListTile(
                        secondary: Icon(
                          controller.themeController.isDarkMode.value
                              ? Icons.dark_mode_rounded
                              : Icons.light_mode_rounded,
                          color: theme.colorScheme.primary,
                        ),
                        title: Text(AppStrings.darkMode.tr),
                        subtitle: Text(
                          controller.themeController.isDarkMode.value
                              ? AppStrings.darkMode.tr
                              : AppStrings.lightMode.tr,
                          style: AppTextStyles.caption,
                        ),
                        value: controller.themeController.isDarkMode.value,
                        onChanged: (_) => controller.toggleTheme(),
                      ),
                    ),
                    const Divider(height: 1),

                    // Language Switch
                    Obx(
                      () => SwitchListTile(
                        secondary: Icon(
                          Icons.language_rounded,
                          color: theme.colorScheme.primary,
                        ),
                        title: Text(AppStrings.language.tr),
                        subtitle: Text(
                          controller.localeService.isBengali
                              ? AppStrings.bengali.tr
                              : AppStrings.english.tr,
                          style: AppTextStyles.caption,
                        ),
                        value: controller.localeService.isBengali,
                        onChanged: (_) => controller.toggleLanguage(),
                      ),
                    ),
                    const Divider(height: 1),

                    // Primary Accent Palette Seeds
                    Padding(
                      padding: const EdgeInsets.all(AppSizes.p16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            AppStrings.primaryColor.tr,
                            style: AppTextStyles.titleMedium,
                          ),
                          const SizedBox(height: AppSizes.p12),
                          Obx(
                            () => Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: List.generate(
                                AppColors.seeds.length,
                                (index) {
                                  final seed = AppColors.seeds[index];
                                  final isSelected =
                                      controller.primaryColorIndex == index;
                                  return GestureDetector(
                                    onTap: () =>
                                        controller.selectColorSeed(index),
                                    child: AnimatedContainer(
                                      duration:
                                          const Duration(milliseconds: 250),
                                      width: 40,
                                      height: 40,
                                      decoration: BoxDecoration(
                                        color: seed,
                                        shape: BoxShape.circle,
                                        border: isSelected
                                            ? Border.all(
                                                color: isDark
                                                    ? Colors.white
                                                    : Colors.black,
                                                width: 3,
                                              )
                                            : null,
                                        boxShadow: [
                                          if (isSelected)
                                            BoxShadow(
                                              color: seed.withAlpha(120),
                                              blurRadius: 8,
                                              offset: const Offset(0, 3),
                                            ),
                                        ],
                                      ),
                                      child: isSelected
                                          ? const Icon(Icons.check,
                                              color: Colors.white, size: 20)
                                          : null,
                                    ),
                                  );
                                },
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppSizes.p28),

              // Section: User-added playlists
              if (Get.isRegistered<HomeController>()) ...[
                Text(
                  'My Playlists',
                  style: AppTextStyles.label.copyWith(
                    color: theme.colorScheme.primary,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: AppSizes.p12),
                Obx(() {
                  final homeCtrl = Get.find<HomeController>();
                  final custom = homeCtrl.customPlaylists;
                  return Card(
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: AppSizes.borderRadiusMd,
                      side: BorderSide(
                        color: isDark
                            ? const Color(0xFF2C2C2C)
                            : const Color(0xFFE5E7EB),
                      ),
                    ),
                    child: Column(
                      children: [
                        if (custom.isEmpty)
                          const ListTile(
                            leading: Icon(Icons.playlist_play_rounded),
                            title: Text('No playlists added yet'),
                            subtitle: Text(
                              'Tap "Add Playlist" on the Home screen to add your own channels.',
                              style: AppTextStyles.caption,
                            ),
                          )
                        else
                          ...custom.map(
                            (cat) => ListTile(
                              leading: const Icon(Icons.playlist_play_rounded),
                              title: Text(cat.label),
                              subtitle: Text(
                                cat.url,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: AppTextStyles.caption,
                              ),
                              trailing: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  IconButton(
                                    icon: const Icon(Icons.edit_outlined),
                                    tooltip: 'Edit Playlist',
                                    onPressed: () =>
                                        _showEditPlaylistDialog(homeCtrl, cat),
                                  ),
                                  IconButton(
                                    icon: const Icon(
                                      Icons.delete_outline_rounded,
                                      color: Colors.redAccent,
                                    ),
                                    tooltip: 'Delete Playlist',
                                    onPressed: () =>
                                        homeCtrl.removeCustomPlaylist(cat.key),
                                  ),
                                ],
                              ),
                            ),
                          ),
                      ],
                    ),
                  );
                }),
                const SizedBox(height: AppSizes.p28),
              ],

              // Section: Cache Management
              Text(
                'Cache & Storage',
                style: AppTextStyles.label.copyWith(
                  color: theme.colorScheme.primary,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: AppSizes.p12),

              Card(
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: AppSizes.borderRadiusMd,
                  side: BorderSide(
                    color: isDark
                        ? const Color(0xFF2C2C2C)
                        : const Color(0xFFE5E7EB),
                  ),
                ),
                child: ListTile(
                  leading: Icon(
                    Icons.cleaning_services_rounded,
                    color: theme.colorScheme.primary,
                  ),
                  title: Text(AppStrings.clearCache.tr),
                  subtitle: const Text(
                    'Remove offline cached playlists and reload fresh data',
                    style: AppTextStyles.caption,
                  ),
                  trailing: const Icon(Icons.delete_outline_rounded,
                      color: Colors.redAccent),
                  onTap: () async {
                    await IptvProvider.instance.clearCache();
                    AppSnackbar.showSuccess(AppStrings.cacheCleared.tr);
                  },
                ),
              ),
              const SizedBox(height: AppSizes.p28),

              // Section: About
              Text(
                AppStrings.aboutApp.tr,
                style: AppTextStyles.label.copyWith(
                  color: theme.colorScheme.primary,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: AppSizes.p12),

              Card(
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: AppSizes.borderRadiusMd,
                  side: BorderSide(
                    color: isDark
                        ? const Color(0xFF2C2C2C)
                        : const Color(0xFFE5E7EB),
                  ),
                ),
                child: Column(
                  children: [
                    ListTile(
                      leading: const Icon(Icons.info_outline_rounded),
                      title: Text(AppStrings.appName.tr),
                      subtitle: const Text('Fresh & Fast Live TV Streaming'),
                      trailing: Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(
                          color: theme.colorScheme.primary.withAlpha(20),
                          borderRadius: AppSizes.borderRadiusFull,
                        ),
                        child: Text(
                          'v1.0.0',
                          style: AppTextStyles.caption.copyWith(
                            color: theme.colorScheme.primary,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                    const Divider(height: 1),
                    const ListTile(
                      leading: Icon(Icons.gavel_rounded),
                      title: Text('Disclaimer'),
                      subtitle: Text(
                        'Tivaly is a media player and does not host, store, '
                        'or broadcast any content. Users are responsible for '
                        'playlists they add.',
                        style: AppTextStyles.caption,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showEditPlaylistDialog(HomeController homeCtrl, CategoryModel cat) {
    final nameCtrl = TextEditingController(text: cat.label);
    final urlCtrl = TextEditingController(text: cat.url);
    String? nameError;
    String? urlError;

    Get.dialog(
      StatefulBuilder(
        builder: (context, setDialogState) {
          return AlertDialog(
            title: const Text('Edit Playlist'),
            content: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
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
                      errorText: urlError,
                    ),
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
                  await homeCtrl.updateCustomPlaylist(cat.key, label, url);
                  Get.back();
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
