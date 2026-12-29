import 'dart:convert';
import 'package:hive_flutter/hive_flutter.dart';
import '../models/channel_model.dart';

/// Provider for local favorite channels persistence using Hive.
class FavoritesProvider {
  static const String _boxName = 'favorites';
  Box? _box;

  FavoritesProvider({Box? box}) : _box = box;

  static final FavoritesProvider instance = FavoritesProvider();

  Future<void> init() async {
    if (_box == null || !_box!.isOpen) {
      try {
        _box = await Hive.openBox(_boxName);
      } catch (_) {
        // Fallback or test environment
      }
    }
  }

  Future<List<ChannelModel>> getAll() async {
    await init();
    if (_box == null || !_box!.isOpen) return [];
    return _box!.values
        .map((raw) => ChannelModel.fromJson(jsonDecode(raw as String)))
        .toList();
  }

  Future<bool> isFavorite(String channelId) async {
    await init();
    if (_box == null || !_box!.isOpen) return false;
    return _box!.containsKey(channelId);
  }

  Future<void> toggle(ChannelModel channel) async {
    await init();
    if (_box == null || !_box!.isOpen) return;
    if (_box!.containsKey(channel.id)) {
      await _box!.delete(channel.id);
    } else {
      await _box!.put(channel.id, jsonEncode(channel.toJson()));
    }
  }

  Future<void> clearAll() async {
    await init();
    await _box?.clear();
  }
}
