import '../models/channel_model.dart';

/// Parses standard #EXTM3U playlists as published by iptv-org.
///
/// Example entry:
/// #EXTINF:-1 tvg-id="ChannelId" tvg-logo="https://.../logo.png" group-title="News",Channel Name
/// https://stream-url.example/index.m3u8
class M3uParser {
  static final RegExp _logoRe = RegExp(r'tvg-logo="([^"]*)"');
  static final RegExp _groupRe = RegExp(r'group-title="([^"]*)"');
  static final RegExp _tvgIdRe = RegExp(r'tvg-id="([^"]*)"');

  static List<ChannelModel> parse(String content, {String? categoryKey}) {
    final lines = content.split('\n');
    final channels = <ChannelModel>[];

    String? name;
    String? logo;
    String? group;
    String? tvgId;

    for (var rawLine in lines) {
      final line = rawLine.trim();
      if (line.isEmpty) continue;

      if (line.startsWith('#EXTINF')) {
        final commaIndex = line.indexOf(',');
        name = commaIndex != -1 && commaIndex < line.length - 1
            ? line.substring(commaIndex + 1).trim()
            : 'Unknown Channel';
        logo = _logoRe.firstMatch(line)?.group(1) ?? '';
        group = _groupRe.firstMatch(line)?.group(1) ?? 'Other';
        tvgId = _tvgIdRe.firstMatch(line)?.group(1);
      } else if (line.startsWith('#')) {
        // Skip metadata / directive lines (#EXTVLCOPT, #EXTGRP, etc.)
        continue;
      } else {
        // Stream URL line
        if (name != null && line.startsWith('http')) {
          final id =
              tvgId != null && tvgId.isNotEmpty ? tvgId : _stableHash(line);
          channels.add(
            ChannelModel(
              id: id,
              name: name,
              logoUrl: logo ?? '',
              streamUrl: line,
              group: group ?? 'Other',
              tvgId: tvgId,
              categoryKey: categoryKey,
            ),
          );
        }
        name = null;
        logo = null;
        group = null;
        tvgId = null;
      }
    }

    return channels;
  }

  /// Deterministic FNV-1a hash so channel IDs remain identical across app restarts and platforms.
  static String _stableHash(String input) {
    var hash = 0x811c9dc5;
    for (var i = 0; i < input.length; i++) {
      hash ^= input.codeUnitAt(i);
      hash = (hash * 0x01000193) & 0xFFFFFFFF;
    }
    return 'ch_${hash.toRadixString(16)}';
  }
}
