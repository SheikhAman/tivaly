import 'dart:convert';
import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:hive_flutter/hive_flutter.dart';
import '../helpers/m3u_parser.dart';
import '../models/category_model.dart';
import '../models/channel_model.dart';

List<ChannelModel> _parseInIsolate(Map<String, String> payload) {
  return M3uParser.parse(
    payload['content'] ?? '',
    categoryKey: payload['categoryKey'],
  );
}

/// Fetches, parses, and caches iptv-org playlists with stale-while-revalidate strategy.
class IptvProvider {
  static const String _boxName = 'playlist_cache';
  static const Duration maxAge = Duration(hours: 6);

  final Dio _dio;
  Box? _box;

  IptvProvider({Dio? dio, Box? box})
      : _dio = dio ??
            Dio(
              BaseOptions(
                connectTimeout: const Duration(seconds: 20),
                receiveTimeout: const Duration(seconds: 45),
                headers: kIsWeb ? null : {'User-Agent': 'Tivaly/2.0'},
              ),
            ),
        _box = box;

  static final IptvProvider instance = IptvProvider();

  Future<void> init() async {
    if (_box == null || !_box!.isOpen) {
      try {
        _box = await Hive.openBox(_boxName);
      } catch (_) {
        // Box might already be open or running in testing environment
      }
    }
  }

  Future<List<ChannelModel>> getChannels(
    CategoryModel category, {
    bool forceRefresh = false,
  }) async {
    await init();
    final cached = _readCache(category.key);

    if (!forceRefresh && cached != null) {
      final age = DateTime.now().difference(cached.fetchedAt);
      if (age < maxAge) {
        return cached.channels;
      }
      // Stale but present: return immediately, refresh in background
      _refresh(category);
      return cached.channels;
    }

    try {
      return await _refresh(category);
    } catch (e) {
      if (cached != null) {
        // Network failed but cached copy available
        return cached.channels;
      }
      rethrow;
    }
  }

  Future<List<ChannelModel>> _refresh(CategoryModel category) async {
    final response = await _dio.get<String>(
      category.url,
      options: Options(responseType: ResponseType.plain),
    );
    final content = response.data ?? '';
    final channels = kIsWeb
        ? M3uParser.parse(content, categoryKey: category.key)
        : await compute(_parseInIsolate, {
            'content': content,
            'categoryKey': category.key,
          });
    _writeCache(category.key, channels);
    return channels;
  }

  _CachedPlaylist? _readCache(String key) {
    if (_box == null || !_box!.isOpen) return null;
    final raw = _box?.get(key) as String?;
    if (raw == null) return null;
    try {
      final decoded = jsonDecode(raw) as Map<String, dynamic>;
      final fetchedAt = DateTime.parse(decoded['fetchedAt'] as String);
      final list = (decoded['channels'] as List)
          .map((e) => ChannelModel.fromJson(e as Map<String, dynamic>))
          .toList();
      return _CachedPlaylist(fetchedAt: fetchedAt, channels: list);
    } catch (_) {
      return null;
    }
  }

  void _writeCache(String key, List<ChannelModel> channels) {
    if (_box == null || !_box!.isOpen) return;
    final payload = jsonEncode({
      'fetchedAt': DateTime.now().toIso8601String(),
      'channels': channels.map((c) => c.toJson()).toList(),
    });
    _box?.put(key, payload);
  }

  Future<void> clearCache() async {
    await init();
    await _box?.clear();
  }
}

class _CachedPlaylist {
  final DateTime fetchedAt;
  final List<ChannelModel> channels;
  _CachedPlaylist({required this.fetchedAt, required this.channels});
}
