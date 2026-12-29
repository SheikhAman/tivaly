import 'package:get/get.dart';
import 'storage_service.dart';

/// Tracks temporarily unavailable stream URLs with a cooldown TTL so dead
/// channels are hidden automatically without probing thousands of links up front.
class DeadChannelService extends GetxService {
  static DeadChannelService get to => Get.find();

  static const String _storageKey = 'dead_channel_urls';
  static const Duration cooldown = Duration(hours: 6);

  /// Reactive map of streamUrl -> epoch milliseconds when marked dead.
  final RxMap<String, int> _deadMap = <String, int>{}.obs;

  /// Incremented whenever the dead set changes so listeners can re-filter.
  final RxInt version = 0.obs;

  @override
  void onInit() {
    super.onInit();
    _load();
  }

  void _load() {
    if (!Get.isRegistered<StorageService>()) return;
    final raw = StorageService.to.read<Map>(_storageKey);
    if (raw == null) return;
    final now = DateTime.now().millisecondsSinceEpoch;
    final cutoff = now - cooldown.inMilliseconds;
    final active = <String, int>{};
    raw.forEach((key, value) {
      if (key is String && value is int && value > cutoff) {
        active[key] = value;
      }
    });
    _deadMap.assignAll(active);
    if (active.length != raw.length) {
      _persist();
    }
  }

  void _persist() {
    if (!Get.isRegistered<StorageService>()) return;
    StorageService.to.write(_storageKey, Map<String, int>.from(_deadMap));
  }

  bool isDead(String streamUrl) {
    final ts = _deadMap[streamUrl];
    if (ts == null) return false;
    final expired =
        DateTime.now().millisecondsSinceEpoch - ts > cooldown.inMilliseconds;
    if (expired) {
      _deadMap.remove(streamUrl);
      _persist();
      version.value++;
      return false;
    }
    return true;
  }

  void markDead(String streamUrl) {
    if (streamUrl.isEmpty) return;
    _deadMap[streamUrl] = DateTime.now().millisecondsSinceEpoch;
    _persist();
    version.value++;
  }

  void markAlive(String streamUrl) {
    if (_deadMap.remove(streamUrl) != null) {
      _persist();
      version.value++;
    }
  }

  void clear() {
    if (_deadMap.isEmpty) return;
    _deadMap.clear();
    _persist();
    version.value++;
  }
}
