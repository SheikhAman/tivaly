import 'package:country_flags/country_flags.dart';
import 'package:flutter/material.dart';
import '../../../../app/core/values/app_colors.dart';
import '../../../../app/core/values/app_sizes.dart';
import '../../../data/models/category_model.dart';

class CategoryCard extends StatefulWidget {
  final CategoryModel category;
  final VoidCallback onTap;

  const CategoryCard({
    super.key,
    required this.category,
    required this.onTap,
  });

  @override
  State<CategoryCard> createState() => _CategoryCardState();
}

class _CategoryCardState extends State<CategoryCard> {
  bool _isHovered = false;

  String? _countryCodeForKey(String key) {
    switch (key) {
      case 'bangladesh':
        return 'BD';
      case 'india':
        return 'IN';
      case 'pakistan':
        return 'PK';
      case 'uk':
        return 'GB';
      case 'usa':
        return 'US';
      default:
        return null;
    }
  }

  IconData _iconForKey(String key) {
    switch (key) {
      case 'worldwide':
        return Icons.public_rounded;
      case 'movies':
        return Icons.movie_creation_rounded;
      case 'kids':
        return Icons.child_care_rounded;
      case 'sports':
        return Icons.sports_soccer_rounded;
      case 'news':
        return Icons.newspaper_rounded;
      case 'music':
        return Icons.music_note_rounded;
      case 'entertainment':
        return Icons.live_tv_rounded;
      case 'documentary':
        return Icons.video_camera_back_rounded;
      case 'animation':
        return Icons.auto_awesome_rounded;
      default:
        return Icons.playlist_play_rounded;
    }
  }

  Color _accentForKey(String key, Color fallback) {
    switch (key) {
      case 'worldwide':
        return const Color(0xFF6366F1);
      case 'bangladesh':
        return const Color(0xFF10B981);
      case 'movies':
        return const Color(0xFF8B5CF6);
      case 'kids':
        return const Color(0xFFF59E0B);
      case 'sports':
        return const Color(0xFF1CE783);
      case 'news':
        return const Color(0xFF38BDF8);
      case 'music':
        return const Color(0xFFEC4899);
      case 'entertainment':
        return const Color(0xFFEF4444);
      case 'india':
        return const Color(0xFFF97316);
      case 'pakistan':
        return const Color(0xFF22C55E);
      case 'uk':
        return const Color(0xFF3B82F6);
      case 'usa':
        return const Color(0xFF60A5FA);
      case 'documentary':
        return const Color(0xFF14B8A6);
      case 'animation':
        return const Color(0xFFA855F7);
      default:
        return fallback;
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final accent = _accentForKey(widget.category.key, theme.colorScheme.primary);
    final iconData = _iconForKey(widget.category.key);

    return MouseRegion(
      onEnter: (_) => setState(() => _isHovered = true),
      onExit: (_) => setState(() => _isHovered = false),
      child: AnimatedScale(
        scale: _isHovered ? 1.03 : 1.0,
        duration: const Duration(milliseconds: 180),
        curve: Curves.easeOutCubic,
        child: Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(AppSizes.radiusLg),
            color: isDark ? AppColors.obsidianCard : theme.cardColor,
            border: Border.all(
              color: _isHovered
                  ? accent.withAlpha(180)
                  : (isDark ? AppColors.glassBorder : AppColors.borderLight),
              width: _isHovered ? 1.5 : 1.0,
            ),
            boxShadow: [
              BoxShadow(
                color: _isHovered
                    ? accent.withAlpha(isDark ? 65 : 35)
                    : (isDark
                        ? Colors.black.withAlpha(60)
                        : Colors.black.withAlpha(10)),
                blurRadius: _isHovered ? 16 : 8,
                offset: Offset(0, _isHovered ? 6 : 3),
              ),
            ],
          ),
          child: Material(
            color: Colors.transparent,
            borderRadius: BorderRadius.circular(AppSizes.radiusLg),
            child: InkWell(
              onTap: widget.onTap,
              borderRadius: BorderRadius.circular(AppSizes.radiusLg),
              splashColor: accent.withAlpha(40),
              highlightColor: accent.withAlpha(20),
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSizes.p12,
                  vertical: AppSizes.p10,
                ),
                child: Row(
                  children: [
                    Container(
                      width: 44,
                      height: 44,
                      decoration: BoxDecoration(
                        color: accent.withAlpha(isDark ? 38 : 22),
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: accent.withAlpha(isDark ? 90 : 45),
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: accent.withAlpha(isDark ? 45 : 22),
                            blurRadius: 12,
                            spreadRadius: 1,
                          ),
                        ],
                      ),
                      alignment: Alignment.center,
                      child: _countryCodeForKey(widget.category.key) != null
                          ? CountryFlags.flag(
                              _countryCodeForKey(widget.category.key)!,
                              height: 20,
                              width: 28,
                              borderRadius: 4,
                            )
                          : Icon(
                              iconData,
                              size: 22,
                              color: isDark ? Colors.white : accent,
                            ),
                    ),
                    const SizedBox(width: AppSizes.p10),
                    Expanded(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            widget.category.label,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: theme.textTheme.titleSmall?.copyWith(
                              fontWeight: FontWeight.w700,
                              letterSpacing: 0.1,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            'Live Channels',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: isDark
                                  ? AppColors.textMutedDark
                                  : AppColors.textMutedLight,
                              fontSize: 10.5,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
