import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:shimmer/shimmer.dart';
import '../values/app_colors.dart';

/// Expert-level channel logo widget with persistent disk/memory caching,
/// branded Tivaly logo shimmer placeholder, and clean fallback handling.
class CachedChannelLogo extends StatelessWidget {
  final String url;
  final double size;
  final double borderRadius;
  final BoxFit fit;

  const CachedChannelLogo({
    super.key,
    required this.url,
    this.size = 40,
    this.borderRadius = 9,
    this.fit = BoxFit.contain,
  });

  @override
  Widget build(BuildContext context) {
    final cachePx = (size * 2.5).round().clamp(64, 256);

    if (url.trim().isEmpty) {
      return _fallback();
    }

    return ClipRRect(
      borderRadius: BorderRadius.circular(borderRadius),
      child: SizedBox(
        width: size,
        height: size,
        child: CachedNetworkImage(
          imageUrl: url.trim(),
          fit: fit,
          memCacheWidth: cachePx,
          memCacheHeight: cachePx,
          fadeInDuration: const Duration(milliseconds: 150),
          fadeOutDuration: const Duration(milliseconds: 100),
          placeholder: (_, __) => _shimmerPlaceholder(),
          errorWidget: (_, __, ___) => _fallback(),
        ),
      ),
    );
  }

  Widget _shimmerPlaceholder() {
    return Shimmer.fromColors(
      baseColor: AppColors.obsidianCard,
      highlightColor: AppColors.obsidianElevated,
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          color: AppColors.obsidianCard,
          borderRadius: BorderRadius.circular(borderRadius),
        ),
        padding: EdgeInsets.all(size * 0.2),
        child: Image.asset(
          'assets/app_icon.png',
          fit: BoxFit.contain,
        ),
      ),
    );
  }

  Widget _fallback() {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: AppColors.obsidianCard,
        borderRadius: BorderRadius.circular(borderRadius),
      ),
      child: Icon(
        Icons.live_tv_rounded,
        size: size * 0.5,
        color: Colors.white54,
      ),
    );
  }
}
