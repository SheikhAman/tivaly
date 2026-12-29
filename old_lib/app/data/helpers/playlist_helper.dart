import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:hive_flutter/hive_flutter.dart';

import '../models/category.dart';
import '../models/channel.dart';
import 'm3u_parser.dart';

/// Fetches, parses, and caches iptv-org playlists.
///
/// Cache-first strategy: if a cached copy exists it is returned immediately
/// (so the UI never blocks on network), and a background refresh keeps it
/// current. Cache entries older than [maxAge] are treated as stale and
/// refetched synchronously instead.
class PlaylistHelper {
  PlaylistHelper._internal();
  static final PlaylistHelper instance = PlaylistHelper._internal();

  static const String _boxName = 'playlist_cache';
  static const Duration maxAge = Duration(hours: 6);

  final Dio _dio = Dio(
    BaseOptions(
      connectTimeout: const Duration(seconds: 20),
      receiveTimeout: const Duration(seconds: 45),
      headers: {'User-Agent': 'iptv_stream_app/1.0'},
    ),
  );

  Box? _box;

  Future<void> init() async {
    _box ??= await Hive.openBox(_boxName);
  }

  Future<List<Channel>> getChannels(
    Category category, {
    bool forceRefresh = false,
  }) async {
    await init();
    final cached = _readCache(category.key);

    if (!forceRefresh && cached != null) {
      final age = DateTime.now().difference(cached.fetchedAt);
      if (age < maxAge) {
        return cached.channels;
      }
      // Stale but present: return it immediately, refresh in background.
      _refresh(category); // fire and forget
      return cached.channels;
    }

    try {
      return await _refresh(category);
    } catch (e) {
      if (cached != null) {
        // Network failed but we have something to show.
        return cached.channels;
      }
      rethrow;
    }
  }

  Future<List<Channel>> _refresh(Category category) async {
    final response = await _dio.get<String>(
      category.url,
      options: Options(responseType: ResponseType.plain),
    );
    final content = response.data ?? '';
    final channels = M3uParser.parse(content, categoryKey: category.key);
    _writeCache(category.key, channels);
    return channels;
  }

  _CachedPlaylist? _readCache(String key) {
    final raw = _box?.get(key) as String?;
    if (raw == null) return null;
    try {
      final decoded = jsonDecode(raw) as Map<String, dynamic>;
      final fetchedAt = DateTime.parse(decoded['fetchedAt'] as String);
      final list = (decoded['channels'] as List)
          .map((e) => Channel.fromJson(e as Map<String, dynamic>))
          .toList();
      return _CachedPlaylist(fetchedAt: fetchedAt, channels: list);
    } catch (_) {
      return null;
    }
  }

  void _writeCache(String key, List<Channel> channels) {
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
  final List<Channel> channels;
  _CachedPlaylist({required this.fetchedAt, required this.channels});
}
