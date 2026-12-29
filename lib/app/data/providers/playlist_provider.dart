import 'dart:convert';
import 'package:hive_flutter/hive_flutter.dart';
import '../models/category_model.dart';

/// Persists user-added custom M3U playlist URLs in Hive.
class PlaylistProvider {
  static const String _boxName = 'custom_playlists';
  static const String _key = 'playlists';

  Box? _box;

  Future<void> init() async {
    if (_box == null || !_box!.isOpen) {
      try {
        _box = await Hive.openBox(_boxName);
      } catch (_) {}
    }
  }

  Future<List<CategoryModel>> getCustomPlaylists() async {
    await init();
    if (_box == null || !_box!.isOpen) return [];
    final raw = _box?.get(_key) as String?;
    if (raw == null || raw.isEmpty) return [];
    try {
      final list = jsonDecode(raw) as List;
      return list
          .map((e) => CategoryModel.fromJson(e as Map<String, dynamic>))
          .toList();
    } catch (_) {
      return [];
    }
  }

  Future<List<CategoryModel>> addPlaylist(String label, String url) async {
    final current = await getCustomPlaylists();
    final key = 'custom_${DateTime.now().millisecondsSinceEpoch}';
    final item = CategoryModel(
      key: key,
      label: label.trim(),
      emoji: '📡',
      url: url.trim(),
    );
    current.add(item);
    await _save(current);
    return current;
  }

  Future<List<CategoryModel>> updatePlaylist(
    String key,
    String label,
    String url,
  ) async {
    final current = await getCustomPlaylists();
    final idx = current.indexWhere((c) => c.key == key);
    if (idx != -1) {
      current[idx] = CategoryModel(
        key: key,
        label: label.trim(),
        emoji: current[idx].emoji,
        url: url.trim(),
      );
      await _save(current);
    }
    return current;
  }

  Future<List<CategoryModel>> removePlaylist(String key) async {
    final current = await getCustomPlaylists();
    current.removeWhere((c) => c.key == key);
    await _save(current);
    return current;
  }

  Future<void> _save(List<CategoryModel> list) async {
    await init();
    if (_box == null || !_box!.isOpen) return;
    await _box?.put(_key, jsonEncode(list.map((e) => e.toJson()).toList()));
  }
}
