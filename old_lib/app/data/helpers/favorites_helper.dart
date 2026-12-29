import 'dart:convert';

import 'package:hive_flutter/hive_flutter.dart';

import '../models/channel.dart';

class FavoritesHelper {
  FavoritesHelper._internal();
  static final FavoritesHelper instance = FavoritesHelper._internal();

  static const String _boxName = 'favorites';
  Box? _box;

  Future<void> init() async {
    _box ??= await Hive.openBox(_boxName);
  }

  Future<List<Channel>> getAll() async {
    await init();
    return _box!.values
        .map((raw) => Channel.fromJson(jsonDecode(raw as String)))
        .toList();
  }

  Future<bool> isFavorite(String channelId) async {
    await init();
    return _box!.containsKey(channelId);
  }

  Future<void> toggle(Channel channel) async {
    await init();
    if (_box!.containsKey(channel.id)) {
      await _box!.delete(channel.id);
    } else {
      await _box!.put(channel.id, jsonEncode(channel.toJson()));
    }
  }
}
