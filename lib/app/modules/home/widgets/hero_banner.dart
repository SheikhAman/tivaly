import 'dart:async';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../../app/core/routes/app_routes.dart';
import '../../../../app/core/values/app_colors.dart';
import '../../../../app/core/values/app_sizes.dart';
import '../../../data/models/category_model.dart';
import '../../dashboard/controllers/dashboard_controller.dart';
import '../../favorites/controllers/favorite_controller.dart';

class HeroBanner extends StatefulWidget {
  const HeroBanner({super.key});

  @override
  State<HeroBanner> createState() => _HeroBannerState();
}

class _HeroBannerState extends State<HeroBanner> {
  final PageController _pageController = PageController();
  Timer? _autoSlideTimer;
  int _currentPage = 0;
  bool _isHovering = false;

  @override
  void initState() {
    super.initState();
    _startAutoSlide();
  }

  void _startAutoSlide() {
    _autoSlideTimer?.cancel();
    _autoSlideTimer = Timer.periodic(const Duration(seconds: 5), (_) {
      if (!mounted || _isHovering || !_pageController.hasClients) return;
      final next = (_currentPage + 1) % _slides.length;
      _pageController.animateToPage(
        next,
        duration: const Duration(milliseconds: 420),
        curve: Curves.easeInOutCubic,
      );
    });
  }

  static final List<_HeroSlide> _slides = [
    _HeroSlide(
      badge: 'LIVE STREAMING',
      title: 'Tivaly Cinema Hub',
      subtitle:
          'Stream global HD channels, live sports, movies & news with zero clutter.',
      ctaLabel: 'Watch Worldwide',
      category: kCategories[0],
      accentColor: AppColors.primary,
      mainIcon: Icons.live_tv_rounded,
      subIcons: const [
        Icons.public_rounded,
        Icons.hd_rounded,
        Icons.podcasts_rounded,
      ],
      tagLabel: '11K+ CHANNELS',
    ),
    _HeroSlide(
      badge: 'LIVE SPORTS',
      title: 'Matchday & Arena',
      subtitle:
          'Catch live football, cricket, motorsport & global sports networks.',
      ctaLabel: 'Explore Sports',
      category: kCategories[4],
      accentColor: const Color(0xFF1CE783),
      mainIcon: Icons.sports_soccer_rounded,
      subIcons: const [
        Icons.sports_cricket_rounded,
        Icons.emoji_events_rounded,
        Icons.sports_motorsports_rounded,
      ],
      tagLabel: 'LIVE MATCHES',
    ),
    _HeroSlide(
      badge: 'CINEMA & SERIES',
      title: '24/7 Movies & Drama',
      subtitle:
          'Non-stop cinema channels and entertainment streams ready to play.',
      ctaLabel: 'Browse Movies',
      category: kCategories[2],
      accentColor: const Color(0xFF8B5CF6),
      mainIcon: Icons.movie_creation_rounded,
      subIcons: const [
        Icons.theaters_rounded,
        Icons.local_movies_rounded,
        Icons.high_quality_rounded,
      ],
      tagLabel: 'HD CINEMA',
    ),
    _HeroSlide(
      badge: 'KIDS & CARTOONS',
      title: 'Cartoons & Family Fun',
      subtitle:
          'Safe, colorful cartoons, animation & family entertainment all day.',
      ctaLabel: 'Watch Kids',
      category: kCategories[3],
      accentColor: const Color(0xFFF59E0B),
      mainIcon: Icons.toys_rounded,
      subIcons: const [
        Icons.auto_awesome_rounded,
        Icons.child_care_rounded,
        Icons.celebration_rounded,
      ],
      tagLabel: 'KIDS ZONE',
    ),
  ];

  @override
  void dispose() {
    _autoSlideTimer?.cancel();
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return MouseRegion(
      onEnter: (_) => _isHovering = true,
      onExit: (_) => _isHovering = false,
      child: Column(
      children: [
        SizedBox(
          height: 162,
          child: PageView.builder(
            controller: _pageController,
            itemCount: _slides.length,
            onPageChanged: (idx) => setState(() => _currentPage = idx),
            itemBuilder: (context, index) {
              final slide = _slides[index];
              return Container(
                margin: const EdgeInsets.fromLTRB(
                  AppSizes.p16,
                  AppSizes.p8,
                  AppSizes.p16,
                  AppSizes.p6,
                ),
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSizes.p16,
                  vertical: AppSizes.p12,
                ),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(AppSizes.radiusXl),
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: isDark
                        ? [
                            AppColors.obsidianCard,
                            slide.accentColor.withAlpha(65),
                          ]
                        : [
                            slide.accentColor.withAlpha(24),
                            theme.colorScheme.secondary.withAlpha(18),
                          ],
                  ),
                  border: Border.all(
                    color: isDark
                        ? AppColors.glassBorder
                        : slide.accentColor.withAlpha(45),
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: slide.accentColor.withAlpha(isDark ? 35 : 14),
                      blurRadius: 18,
                      offset: const Offset(0, 6),
                    ),
                  ],
                ),
                child: LayoutBuilder(
                  builder: (context, constraints) {
                    final showArtwork = constraints.maxWidth >= 520;
                    return Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 10,
                                      vertical: 4,
                                    ),
                                    decoration: BoxDecoration(
                                      color:
                                          AppColors.liveIndicator.withAlpha(32),
                                      borderRadius: BorderRadius.circular(20),
                                      border: Border.all(
                                        color: AppColors.liveIndicator
                                            .withAlpha(110),
                                      ),
                                    ),
                                    child: Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        Container(
                                          width: 6,
                                          height: 6,
                                          decoration: const BoxDecoration(
                                            color: AppColors.liveIndicator,
                                            shape: BoxShape.circle,
                                          ),
                                        ),
                                        const SizedBox(width: 6),
                                        Text(
                                          slide.badge,
                                          style: const TextStyle(
                                            color: AppColors.liveIndicator,
                                            fontSize: 10,
                                            fontWeight: FontWeight.w800,
                                            letterSpacing: 0.7,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  const Spacer(),
                                  if (!showArtwork &&
                                      Get.isRegistered<FavoriteController>())
                                    _SavedChip(isDark: isDark),
                                ],
                              ),
                              const SizedBox(height: AppSizes.p8),
                              Text(
                                slide.title,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: theme.textTheme.titleMedium?.copyWith(
                                  fontWeight: FontWeight.w800,
                                  letterSpacing: -0.3,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                slide.subtitle,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: theme.textTheme.bodySmall?.copyWith(
                                  color: isDark
                                      ? AppColors.textSecondaryDark
                                      : AppColors.textSecondaryLight,
                                ),
                              ),
                              const Spacer(),
                              Row(
                                children: [
                                  ElevatedButton.icon(
                                    onPressed: () => Get.toNamed(
                                      AppRoutes.channel,
                                      arguments: slide.category,
                                    ),
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor:
                                          theme.colorScheme.primary,
                                      foregroundColor: Colors.white,
                                      minimumSize: const Size(0, 36),
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 14,
                                        vertical: 8,
                                      ),
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(20),
                                      ),
                                    ),
                                    icon: const Icon(
                                      Icons.play_arrow_rounded,
                                      size: 18,
                                    ),
                                    label: Text(
                                      slide.ctaLabel,
                                      style: const TextStyle(
                                        fontSize: 12,
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 10),
                                  OutlinedButton.icon(
                                    onPressed: () {
                                      if (Get.isRegistered<
                                          DashboardController>()) {
                                        Get.find<DashboardController>()
                                            .changeTabIndex(2);
                                      }
                                    },
                                    style: OutlinedButton.styleFrom(
                                      minimumSize: const Size(0, 36),
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 12,
                                        vertical: 8,
                                      ),
                                      side: BorderSide(
                                        color: isDark
                                            ? Colors.white24
                                            : AppColors.borderLight,
                                      ),
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(20),
                                      ),
                                    ),
                                    icon: const Icon(
                                      Icons.search_rounded,
                                      size: 16,
                                    ),
                                    label: const Text(
                                      'Search',
                                      style: TextStyle(fontSize: 12),
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                        if (showArtwork) ...[
                          const SizedBox(width: 20),
                          _SlideArtwork(slide: slide, isDark: isDark),
                        ],
                      ],
                    );
                  },
                ),
              );
            },
          ),
        ),
        // Clickable Dot Indicators
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: List.generate(_slides.length, (index) {
            final isActive = index == _currentPage;
            return MouseRegion(
              cursor: SystemMouseCursors.click,
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: () {
                  _pageController.animateToPage(
                    index,
                    duration: const Duration(milliseconds: 280),
                    curve: Curves.easeOutCubic,
                  );
                },
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 4,
                    vertical: 6,
                  ),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 220),
                    height: 6,
                    width: isActive ? 22 : 6,
                    decoration: BoxDecoration(
                      color: isActive
                          ? theme.colorScheme.primary
                          : (isDark ? Colors.white24 : Colors.black26),
                      borderRadius: BorderRadius.circular(4),
                    ),
                  ),
                ),
              ),
            );
          }),
        ),
        const SizedBox(height: AppSizes.p4),
      ],
    ),
    );
  }
}

class _SavedChip extends StatelessWidget {
  final bool isDark;

  const _SavedChip({required this.isDark});

  @override
  Widget build(BuildContext context) {
    return Obx(
      () => Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
        decoration: BoxDecoration(
          color: isDark ? Colors.white10 : Colors.black.withAlpha(14),
          borderRadius: BorderRadius.circular(20),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.favorite_rounded,
              size: 13,
              color: Colors.redAccent,
            ),
            const SizedBox(width: 5),
            Text(
              '${FavoriteController.to.favorites.length} Saved',
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w600,
                color: isDark ? Colors.white70 : Colors.black87,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SlideArtwork extends StatelessWidget {
  final _HeroSlide slide;
  final bool isDark;

  const _SlideArtwork({required this.slide, required this.isDark});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 240,
      height: double.infinity,
      child: Stack(
        alignment: Alignment.center,
        children: [
          // Radial ambient glow
          Container(
            width: 170,
            height: 170,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: RadialGradient(
                colors: [
                  slide.accentColor.withAlpha(isDark ? 90 : 55),
                  slide.accentColor.withAlpha(0),
                ],
              ),
            ),
          ),
          // Floating sub-icon badges
          Positioned(
            left: 14,
            top: 12,
            child: _FloatingIcon(
              icon: slide.subIcons[0],
              color: slide.accentColor,
              isDark: isDark,
            ),
          ),
          Positioned(
            right: 16,
            top: 10,
            child: _FloatingIcon(
              icon: slide.subIcons[1],
              color: Colors.white,
              isDark: isDark,
            ),
          ),
          Positioned(
            left: 24,
            bottom: 12,
            child: _FloatingIcon(
              icon: slide.subIcons[2],
              color: AppColors.secondary,
              isDark: isDark,
            ),
          ),
          // Main focal icon card
          Container(
            width: 82,
            height: 82,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(24),
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  slide.accentColor.withAlpha(220),
                  slide.accentColor.withAlpha(110),
                ],
              ),
              border: Border.all(
                color: Colors.white.withAlpha(70),
                width: 1.5,
              ),
              boxShadow: [
                BoxShadow(
                  color: slide.accentColor.withAlpha(90),
                  blurRadius: 24,
                  offset: const Offset(0, 8),
                ),
              ],
            ),
            child: Icon(
              slide.mainIcon,
              color: Colors.white,
              size: 40,
            ),
          ),
          // Tag pill
          Positioned(
            right: 8,
            bottom: 10,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
              decoration: BoxDecoration(
                color: isDark
                    ? Colors.black.withAlpha(150)
                    : Colors.white.withAlpha(210),
                borderRadius: BorderRadius.circular(14),
                border: Border.all(
                  color: slide.accentColor.withAlpha(120),
                ),
              ),
              child: Text(
                slide.tagLabel,
                style: TextStyle(
                  fontSize: 9.5,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 0.6,
                  color: isDark ? Colors.white : Colors.black87,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _FloatingIcon extends StatelessWidget {
  final IconData icon;
  final Color color;
  final bool isDark;

  const _FloatingIcon({
    required this.icon,
    required this.color,
    required this.isDark,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 34,
      height: 34,
      decoration: BoxDecoration(
        color: isDark
            ? Colors.white.withAlpha(20)
            : Colors.black.withAlpha(12),
        borderRadius: BorderRadius.circular(11),
        border: Border.all(
          color: isDark
              ? Colors.white.withAlpha(32)
              : Colors.black.withAlpha(18),
        ),
      ),
      child: Icon(icon, size: 17, color: color.withAlpha(220)),
    );
  }
}

class _HeroSlide {
  final String badge;
  final String title;
  final String subtitle;
  final String ctaLabel;
  final CategoryModel category;
  final Color accentColor;
  final IconData mainIcon;
  final List<IconData> subIcons;
  final String tagLabel;

  const _HeroSlide({
    required this.badge,
    required this.title,
    required this.subtitle,
    required this.ctaLabel,
    required this.category,
    required this.accentColor,
    required this.mainIcon,
    required this.subIcons,
    required this.tagLabel,
  });
}
