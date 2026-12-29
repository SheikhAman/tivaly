import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../../app/core/values/app_colors.dart';
import '../../../../app/core/values/app_sizes.dart';
import '../../../../app/core/widgets/glass_container.dart';
import '../controllers/player_controller.dart';

/// TiviMate-inspired slide-over Channel Zapper sheet allowing instant channel switching
/// while watching video.
class ChannelZapperSheet extends StatefulWidget {
  final PlayerController controller;

  const ChannelZapperSheet({super.key, required this.controller});

  @override
  State<ChannelZapperSheet> createState() => _ChannelZapperSheetState();
}

class _ChannelZapperSheetState extends State<ChannelZapperSheet> {
  final TextEditingController _searchCtrl = TextEditingController();
  final RxString _query = ''.obs;

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      if (!widget.controller.isZapperOpen.value) {
        return const SizedBox.shrink();
      }

      final queryText = _query.value.trim().toLowerCase();
      final currentId = widget.controller.currentChannel.value.id;
      final filtered = widget.controller.playlist.where((c) {
        if (queryText.isEmpty) return true;
        return c.name.toLowerCase().contains(queryText) ||
            c.group.toLowerCase().contains(queryText);
      }).toList();

      return Align(
        alignment: Alignment.centerRight,
        child: FractionallySizedBox(
          widthFactor: 0.85,
          child: Container(
            constraints: const BoxConstraints(maxWidth: 360),
            margin: const EdgeInsets.symmetric(
                vertical: AppSizes.p12, horizontal: AppSizes.p12),
            child: GlassContainer(
              blur: 24,
              color: AppColors.glassFillDark,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: Colors.white24, width: 1),
              child: Column(
                children: [
                  // Zapper Header
                  Padding(
                    padding: const EdgeInsets.all(AppSizes.p14),
                    child: Row(
                      children: [
                        const Icon(
                          Icons.live_tv_rounded,
                          color: AppColors.primary,
                          size: 20,
                        ),
                        const SizedBox(width: 8),
                        const Text(
                          'Quick Zap Channels',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 15,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const Spacer(),
                        IconButton(
                          icon: const Icon(Icons.close_rounded,
                              color: Colors.white70, size: 20),
                          tooltip: 'Close',
                          onPressed: widget.controller.toggleZapper,
                        ),
                      ],
                    ),
                  ),

                  // Search input
                  Padding(
                    padding:
                        const EdgeInsets.symmetric(horizontal: AppSizes.p14),
                    child: Container(
                      height: 38,
                      decoration: BoxDecoration(
                        color: Colors.white12,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: TextField(
                        controller: _searchCtrl,
                        onChanged: (val) => _query.value = val,
                        style:
                            const TextStyle(color: Colors.white, fontSize: 13),
                        decoration: InputDecoration(
                          hintText: 'Filter channels...',
                          hintStyle: const TextStyle(
                              color: Colors.white38, fontSize: 13),
                          prefixIcon: const Icon(Icons.search_rounded,
                              color: Colors.white60, size: 18),
                          suffixIcon: queryText.isNotEmpty
                              ? IconButton(
                                  icon: const Icon(Icons.clear_rounded,
                                      color: Colors.white60, size: 16),
                                  onPressed: () {
                                    _searchCtrl.clear();
                                    _query.value = '';
                                  },
                                )
                              : const SizedBox.shrink(),
                          border: InputBorder.none,
                          contentPadding:
                              const EdgeInsets.symmetric(vertical: 8),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),
                  const Divider(color: Colors.white12, height: 1),

                  // Channel list
                  Expanded(
                    child: filtered.isEmpty
                        ? const Center(
                            child: Text(
                              'No matching channels',
                              style: TextStyle(
                                  color: Colors.white54, fontSize: 13),
                            ),
                          )
                        : ListView.separated(
                            padding: const EdgeInsets.symmetric(vertical: 6),
                            itemCount: filtered.length,
                            separatorBuilder: (_, __) => const Divider(
                              color: Colors.white10,
                              height: 1,
                              indent: 52,
                            ),
                            itemBuilder: (context, index) {
                              final channel = filtered[index];
                              final isCurrent = channel.id == currentId;

                              return Material(
                                color: isCurrent
                                    ? AppColors.primary.withAlpha(50)
                                    : Colors.transparent,
                                child: InkWell(
                                  onTap: () {
                                    FocusScope.of(context).unfocus();
                                    widget.controller.switchTo(channel);
                                    if (widget.controller.isZapperOpen.value) {
                                      widget.controller.toggleZapper();
                                    }
                                  },
                                  child: Padding(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: AppSizes.p14,
                                      vertical: 10,
                                    ),
                                    child: Row(
                                      children: [
                                        ClipRRect(
                                          borderRadius:
                                              BorderRadius.circular(6),
                                          child: Container(
                                            width: 32,
                                            height: 32,
                                            color: Colors.white10,
                                            child: channel.logoUrl.isNotEmpty
                                                ? CachedNetworkImage(
                                                    imageUrl: channel.logoUrl,
                                                    fit: BoxFit.contain,
                                                    errorWidget: (_, __, ___) =>
                                                        const Icon(
                                                      Icons.live_tv_rounded,
                                                      color: Colors.white54,
                                                      size: 18,
                                                    ),
                                                  )
                                                : const Icon(
                                                    Icons.live_tv_rounded,
                                                    color: Colors.white54,
                                                    size: 18,
                                                  ),
                                          ),
                                        ),
                                        const SizedBox(width: 12),
                                        Expanded(
                                          child: Column(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.start,
                                            children: [
                                              Text(
                                                channel.displayName,
                                                maxLines: 1,
                                                overflow: TextOverflow.ellipsis,
                                                style: TextStyle(
                                                  color: isCurrent
                                                      ? AppColors.primaryLight
                                                      : Colors.white,
                                                  fontSize: 13,
                                                  fontWeight: isCurrent
                                                      ? FontWeight.bold
                                                      : FontWeight.normal,
                                                ),
                                              ),
                                              if (channel.groupLabel.isNotEmpty)
                                                Text(
                                                  channel.qualityTag.isNotEmpty
                                                      ? '${channel.groupLabel}  •  ${channel.qualityTag}'
                                                      : channel.groupLabel,
                                                  maxLines: 1,
                                                  overflow:
                                                      TextOverflow.ellipsis,
                                                  style: const TextStyle(
                                                    color: Colors.white38,
                                                    fontSize: 11,
                                                  ),
                                                ),
                                            ],
                                          ),
                                        ),
                                        if (isCurrent)
                                          const Icon(
                                            Icons.graphic_eq_rounded,
                                            color: AppColors.primaryLight,
                                            size: 18,
                                          ),
                                      ],
                                    ),
                                  ),
                                ),
                              );
                            },
                          ),
                  ),
                ],
              ),
            ),
          ),
        ),
      );
    });
  }
}
