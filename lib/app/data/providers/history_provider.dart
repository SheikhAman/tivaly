import 'dart:convert';
import 'package:hive_flutter/hive_flutter.dart';
import '../models/channel_model.dart';

/// Persists recently watched channels in Hive for the "Continue Watching" rail.
class HistoryProvider {
  static const String _boxName = 'watch_history';
  static const String _key = 'recent_channels';
  static const int maxItems = 15;

  Box? _box;

  Future<void> init() async {
    if (_box == null || !_box!.isOpen) {
      try {
        _box = await Hive.openBox(_boxName);
      } catch (_) {}
    }
  }

  Future<List<ChannelModel>> getHistory() async {
    await init();
    if (_box == null || !_box!.isOpen) return [];
    final raw = _box?.get(_key) as String?;
    if (raw == null || raw.isEmpty) return [];
    try {
      final list = jsonDecode(raw) as List;
      return list
          .map((e) => ChannelModel.fromJson(e as Map<String, dynamic>))
          .toList();
    } catch (_) {
      return [];
    }
  }

  Future<List<ChannelModel>> addToHistory(ChannelModel channel) async {
    final current = await getHistory();
    current.removeWhere((c) => c.id == channel.id);
    current.insert(0, channel);
    if (current.length > maxItems) {
      current.removeRange(maxItems, current.length);
    }
    await _save(current);
    return current;
  }

  Future<void> clearHistory() async {
    await init();
    await _box?.delete(_key);
  }

  Future<void> _save(List<ChannelModel> channels) async {
    await init();
    if (_box == null || !_box!.isOpen) return;
    await _box?.put(_key, jsonEncode(channels.map((c) => c.toJson()).toList()));
  }
}
