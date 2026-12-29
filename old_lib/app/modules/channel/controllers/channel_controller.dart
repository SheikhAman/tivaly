import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../data/models/category.dart';
import '../../../data/models/channel.dart';
import '../../../data/helpers/playlist_helper.dart';

/// Owns the channel list for a single category: fetching, loading/error
/// state, and search/filter. A fresh instance is created per visit to the
/// channel view (via ChannelBinding), reading the category from
/// [Get.arguments].
class ChannelController extends GetxController {
  late final Category category;
  final TextEditingController searchTextController = TextEditingController();

  final RxList<Channel> allChannels = <Channel>[].obs;
  final RxList<Channel> filteredChannels = <Channel>[].obs;
  final RxBool isLoading = true.obs;
  final RxnString errorMessage = RxnString();

  @override
  void onInit() {
    super.onInit();
    category = Get.arguments as Category;
    fetch();
  }

  Future<void> fetch({bool forceRefresh = false}) async {
    isLoading.value = true;
    errorMessage.value = null;
    try {
      final channels = await PlaylistHelper.instance
          .getChannels(category, forceRefresh: forceRefresh);
      allChannels.assignAll(channels);
      _applyFilter();
    } catch (e) {
      errorMessage.value =
          'Could not load channels. Check your connection and try again.';
    } finally {
      isLoading.value = false;
    }
  }

  void search(String query) => _applyFilter(query: query);

  void _applyFilter({String? query}) {
    final q = (query ?? searchTextController.text).trim().toLowerCase();
    filteredChannels.assignAll(
      q.isEmpty
          ? allChannels
          : allChannels.where((c) => c.name.toLowerCase().contains(q)).toList(),
    );
  }

  @override
  void onClose() {
    searchTextController.dispose();
    super.onClose();
  }
}
