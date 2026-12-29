import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:loading_animation_widget/loading_animation_widget.dart';
import '../../../../app/core/values/app_colors.dart';
import '../../../../app/core/widgets/cached_channel_logo.dart';
import '../../../data/models/channel_model.dart';
import '../controllers/player_controller.dart';

class UpNextList extends StatefulWidget {
  final PlayerController controller;

  /// Portrait uses modern card-style rows with index numbers and a highlighted
  /// "now playing" row; landscape / desktop keeps the compact dense list.
  final bool portrait;

  const UpNextList(this.controller, {super.key, this.portrait = false});

  @override
  State<UpNextList> createState() => _UpNextListState();
}

class _UpNextListState extends State<UpNextList> {
  static const int _pageSize = 20;
  final ScrollController _scrollController = ScrollController();
  int _visibleCount = _pageSize;

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
  }

  @override
  void dispose() {
    _scrollController.removeListener(_onScroll);
    _scrollController.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (!_scrollController.hasClients) return;
    final max = _scrollController.position.maxScrollExtent;
    final current = _scrollController.position.pixels;
    if (current >= max - 320) {
      _loadMore();
    }
  }

  void _loadMore() {
    final total = widget.controller.playlist.length;
    if (_visibleCount >= total) return;
    setState(() {
      _visibleCount = (_visibleCount + _pageSize).clamp(0, total);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final currentChannel = widget.controller.currentChannel.value;
      final playlist = widget.controller.playlist;

      if (playlist.isEmpty) {
        return const Center(
          child: Text(
            'No channels in playlist',
            style: TextStyle(color: Colors.white54),
          ),
        );
      }

      final displayedCount =
          _visibleCount < playlist.length ? _visibleCount : playlist.length;
      final hasMore = displayedCount < playlist.length;
      final remaining = playlist.length - displayedCount;

      if (!widget.portrait) {
        return _DenseList(
          controller: widget.controller,
          currentChannel: currentChannel,
          playlist: playlist,
          displayedCount: displayedCount,
          hasMore: hasMore,
          remaining: remaining,
          scrollController: _scrollController,
          onLoadMore: _loadMore,
        );
      }

      return ListView.builder(
        controller: _scrollController,
        padding: const EdgeInsets.fromLTRB(10, 2, 10, 16),
        itemCount: displayedCount + (hasMore ? 1 : 0),
        itemBuilder: (context, index) {
          if (index == displayedCount) {
            return _LoadMoreButton(
              key: ValueKey('upnext_load_$displayedCount'),
              remaining: remaining,
              onTap: _loadMore,
            );
          }

          final channel = playlist[index];
          final isSelected = channel.id == currentChannel.id;

          return Padding(
            padding: const EdgeInsets.only(bottom: 4),
            child: GestureDetector(
              onTap: () {
                if (!isSelected) {
                  widget.controller.switchTo(channel);
                }
              },
              behavior: HitTestBehavior.opaque,
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 180),
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                decoration: BoxDecoration(
                  color: isSelected
                      ? AppColors.primary.withAlpha(24)
                      : Colors.transparent,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: isSelected
                        ? AppColors.primary.withAlpha(96)
                        : Colors.transparent,
                  ),
                ),
                child: Row(
                  children: [
                    SizedBox(
                      width: 22,
                      child: Text(
                        '${index + 1}',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: isSelected ? Colors.white70 : Colors.white24,
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    const SizedBox(width: 6),
                    CachedChannelLogo(
                      url: channel.logoUrl,
                      size: 40,
                      borderRadius: 9,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            channel.displayName,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              color: isSelected ? Colors.white : Colors.white70,
                              fontSize: 13.5,
                              fontWeight: isSelected
                                  ? FontWeight.w700
                                  : FontWeight.w500,
                            ),
                          ),
                          const SizedBox(height: 3),
                          Row(
                            children: [
                              Flexible(
                                child: Text(
                                  channel.groupLabel,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    color: Colors.white38,
                                    fontSize: 11,
                                  ),
                                ),
                              ),
                              if (channel.qualityTag.isNotEmpty) ...[
                                const SizedBox(width: 6),
                                Text(
                                  channel.qualityTag,
                                  style: const TextStyle(
                                    color: Colors.white54,
                                    fontSize: 10,
                                    fontWeight: FontWeight.w600,
                                    letterSpacing: 0.3,
                                  ),
                                ),
                              ],
                            ],
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    _Trailing(selected: isSelected),
                  ],
                ),
              ),
            ),
          );
        },
      );
    });
  }
}

class _LoadMoreButton extends StatefulWidget {
  final int remaining;
  final VoidCallback onTap;

  const _LoadMoreButton({
    super.key,
    required this.remaining,
    required this.onTap,
  });

  @override
  State<_LoadMoreButton> createState() => _LoadMoreButtonState();
}

class _LoadMoreButtonState extends State<_LoadMoreButton> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) widget.onTap();
    });
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: widget.onTap,
      behavior: HitTestBehavior.opaque,
      child: Center(
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 12),
          child: LoadingAnimationWidget.staggeredDotsWave(
            color: AppColors.primary,
            size: 26,
          ),
        ),
      ),
    );
  }
}

/// "Now playing" equalizer chip vs. a subtle play affordance.
class _Trailing extends StatelessWidget {
  final bool selected;

  const _Trailing({required this.selected});

  @override
  Widget build(BuildContext context) {
    if (selected) {
      return Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
        decoration: BoxDecoration(
          color: AppColors.primary.withAlpha(40),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 5,
              height: 5,
              decoration: const BoxDecoration(
                color: AppColors.primary,
                shape: BoxShape.circle,
              ),
            ),
            const SizedBox(width: 5),
            const Text(
              'ON AIR',
              style: TextStyle(
                color: AppColors.primary,
                fontSize: 8.5,
                fontWeight: FontWeight.w800,
                letterSpacing: 0.6,
              ),
            ),
          ],
        ),
      );
    }
    return const Icon(
      Icons.play_arrow_rounded,
      color: Colors.white24,
      size: 20,
    );
  }
}

class _DenseList extends StatelessWidget {
  final PlayerController controller;
  final ChannelModel currentChannel;
  final List<ChannelModel> playlist;
  final int displayedCount;
  final bool hasMore;
  final int remaining;
  final ScrollController scrollController;
  final VoidCallback onLoadMore;

  const _DenseList({
    required this.controller,
    required this.currentChannel,
    required this.playlist,
    required this.displayedCount,
    required this.hasMore,
    required this.remaining,
    required this.scrollController,
    required this.onLoadMore,
  });

  @override
  Widget build(BuildContext context) {
    return ListView.separated(
      controller: scrollController,
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      itemCount: displayedCount + (hasMore ? 1 : 0),
      separatorBuilder: (_, __) => const Divider(
        height: 1,
        color: Colors.white12,
      ),
      itemBuilder: (context, index) {
        if (index == displayedCount) {
          return _LoadMoreButton(
            remaining: remaining,
            onTap: onLoadMore,
          );
        }

        final channel = playlist[index];
        final isSelected = channel.id == currentChannel.id;

        return ListTile(
          dense: true,
          selected: isSelected,
          selectedTileColor: Colors.white12,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(8),
          ),
          leading: CachedChannelLogo(
            url: channel.logoUrl,
            size: 32,
            borderRadius: 6,
          ),
          title: Text(
            channel.displayName,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              color: isSelected ? Colors.white : Colors.white70,
              fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
            ),
          ),
          subtitle: Text(
            channel.qualityTag.isNotEmpty
                ? '${channel.groupLabel}  •  ${channel.qualityTag}'
                : channel.groupLabel,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(color: Colors.white38, fontSize: 11),
          ),
          trailing: isSelected
              ? const Icon(
                  Icons.play_circle_fill_rounded,
                  color: AppColors.primary,
                  size: 20,
                )
              : null,
          onTap: () {
            if (!isSelected) {
              controller.switchTo(channel);
            }
          },
        );
      },
    );
  }
}
