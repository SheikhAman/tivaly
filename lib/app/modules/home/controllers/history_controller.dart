import 'package:get/get.dart';
import '../../../data/models/channel_model.dart';
import '../../../data/providers/history_provider.dart';

class HistoryController extends GetxController {
  static HistoryController get to => Get.find();

  final HistoryProvider _provider;
  final RxList<ChannelModel> recentChannels = <ChannelModel>[].obs;

  HistoryController({HistoryProvider? provider})
      : _provider = provider ?? HistoryProvider();

  @override
  void onInit() {
    super.onInit();
    loadHistory();
  }

  Future<void> loadHistory() async {
    final items = await _provider.getHistory();
    recentChannels.assignAll(items);
  }

  Future<void> recordWatch(ChannelModel channel) async {
    if (channel.streamUrl.isEmpty) return;
    final updated = await _provider.addToHistory(channel);
    recentChannels.assignAll(updated);
  }

  Future<void> clearHistory() async {
    await _provider.clearHistory();
    recentChannels.clear();
  }
}
