import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../core/services/dead_channel_service.dart';
import '../../../data/models/category_model.dart';
import '../../../data/models/channel_model.dart';
import '../../../data/providers/iptv_provider.dart';

class ChannelController extends GetxController {
  final IptvProvider provider;

  ChannelController({IptvProvider? iptvProvider})
      : provider = iptvProvider ?? IptvProvider.instance;

  late final CategoryModel category;
  final TextEditingController searchTextController = TextEditingController();

  static const int pageSize = 20;

  final RxString searchQuery = ''.obs;
  final RxList<ChannelModel> allChannels = <ChannelModel>[].obs;
  final RxList<ChannelModel> filteredChannels = <ChannelModel>[].obs;
  final RxList<ChannelModel> visibleChannels = <ChannelModel>[].obs;
  final RxBool hasMore = false.obs;
  final RxBool isLoading = true.obs;
  final RxnString errorMessage = RxnString();

  int _visibleCount = pageSize;
  Worker? _deadWorker;

  int get remainingCount =>
      (filteredChannels.length - visibleChannels.length).clamp(0, 999999);

  @override
  void onInit() {
    super.onInit();
    if (Get.arguments is CategoryModel) {
      category = Get.arguments as CategoryModel;
    } else if (Get.arguments is Map<String, dynamic>) {
      category = CategoryModel.fromJson(Get.arguments as Map<String, dynamic>);
    } else {
      // Default fallback
      category = kCategories.first;
    }
    if (Get.isRegistered<DeadChannelService>()) {
      _deadWorker = ever<int>(
        DeadChannelService.to.version,
        (_) => _applyFilter(resetPagination: false),
      );
    }
    fetch();
  }

  Future<void> fetch({bool forceRefresh = false}) async {
    isLoading.value = true;
    errorMessage.value = null;
    if (forceRefresh && Get.isRegistered<DeadChannelService>()) {
      DeadChannelService.to.clear();
    }
    try {
      final channels = await provider.getChannels(
        category,
        forceRefresh: forceRefresh,
      );
      allChannels.assignAll(channels);
      _applyFilter();
    } catch (e) {
      errorMessage.value =
          'Could not load channels. Check your connection and try again.';
    } finally {
      isLoading.value = false;
    }
  }

  void search(String query) {
    searchQuery.value = query;
    _applyFilter(query: query);
  }

  void clearSearch() {
    searchTextController.clear();
    search('');
  }

  void loadMore() {
    if (!hasMore.value) return;
    _visibleCount = (_visibleCount + pageSize).clamp(0, filteredChannels.length);
    _syncVisible();
  }

  void _applyFilter({String? query, bool resetPagination = true}) {
    final q = (query ?? searchTextController.text).trim().toLowerCase();
    final deadService = Get.isRegistered<DeadChannelService>()
        ? DeadChannelService.to
        : null;
    filteredChannels.assignAll(
      allChannels.where((c) {
        if (deadService != null && deadService.isDead(c.streamUrl)) {
          return false;
        }
        return q.isEmpty || c.name.toLowerCase().contains(q);
      }).toList(),
    );
    if (resetPagination) {
      _visibleCount = pageSize;
    }
    _syncVisible();
  }

  void _syncVisible() {
    final total = filteredChannels.length;
    final count = _visibleCount < total ? _visibleCount : total;
    visibleChannels.assignAll(filteredChannels.take(count));
    hasMore.value = count < total;
  }

  @override
  void onClose() {
    _deadWorker?.dispose();
    searchTextController.dispose();
    super.onClose();
  }
}
