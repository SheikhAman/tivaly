class ChannelModel {
  final String id;
  final String name;
  final String logoUrl;
  final String streamUrl;
  final String group;
  final String? tvgId;
  final String? categoryKey;

  /// Playlist names usually carry technical suffixes such as "(1080p)",
  /// "[HD]" or "[Not 24/7]". Those look noisy in the UI, so [displayName]
  /// exposes the clean title while [qualityTag] can be shown as a badge.
  late final String displayName = _cleanDisplayName(name);
  late final String qualityTag = _extractQualityTag(name);
  late final String groupLabel = _cleanGroupLabel(group);

  static final RegExp _tagRe = RegExp(r'[\(\[]\s*([^\)\]]+?)\s*[\)\]]');
  static final RegExp _trailingTagRe =
      RegExp(r'[\(\[]\s*([^\)\]]+?)\s*[\)\]]\s*$');
  static final RegExp _resolutionRe =
      RegExp(r'^\d{3,4}[pi]$', caseSensitive: false);
  static const Set<String> _qualityWords = {
    '4k',
    '8k',
    'uhd',
    'fhd',
    'hd',
    'sd',
  };
  static const Set<String> _statusWords = {
    'not 24/7',
    'not 24x7',
    'geo-blocked',
    'geo blocked',
    'geoblocked',
    'offline',
  };

  ChannelModel({
    required this.id,
    required this.name,
    required this.logoUrl,
    required this.streamUrl,
    required this.group,
    this.tvgId,
    this.categoryKey,
  });

  factory ChannelModel.fromJson(Map<String, dynamic> json) => ChannelModel(
        id: json['id'] as String? ?? '',
        name: json['name'] as String? ?? 'Unknown Channel',
        logoUrl: json['logoUrl'] as String? ?? '',
        streamUrl: json['streamUrl'] as String? ?? '',
        group: json['group'] as String? ?? 'Other',
        tvgId: json['tvgId'] as String?,
        categoryKey: json['categoryKey'] as String?,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'logoUrl': logoUrl,
        'streamUrl': streamUrl,
        'group': group,
        'tvgId': tvgId,
        'categoryKey': categoryKey,
      };

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is ChannelModel &&
          runtimeType == other.runtimeType &&
          id == other.id;

  @override
  int get hashCode => id.hashCode;

  static bool _isQualityToken(String token) {
    final lower = token.trim().toLowerCase();
    return _qualityWords.contains(lower) || _resolutionRe.hasMatch(lower);
  }

  static bool _isStatusToken(String token) {
    return _statusWords.contains(token.trim().toLowerCase());
  }

  static String _cleanDisplayName(String raw) {
    var cleaned = raw.trim().replaceAll(RegExp(r'\s+'), ' ');
    var stripped = true;
    while (stripped) {
      stripped = false;
      final match = _trailingTagRe.firstMatch(cleaned);
      if (match == null) break;
      final token = match.group(1) ?? '';
      if (_isQualityToken(token) || _isStatusToken(token)) {
        cleaned = cleaned.substring(0, match.start).trim();
        stripped = true;
      }
    }
    return cleaned.isEmpty ? raw.trim() : cleaned;
  }

  static String _extractQualityTag(String raw) {
    for (final match in _tagRe.allMatches(raw.trim()).toList().reversed) {
      final token = (match.group(1) ?? '').trim();
      if (_resolutionRe.hasMatch(token)) {
        return token.toLowerCase();
      }
      if (_qualityWords.contains(token.toLowerCase())) {
        return token.toUpperCase();
      }
    }
    return '';
  }

  static String _cleanGroupLabel(String raw) {
    final value = raw.trim();
    if (value.isEmpty ||
        value.toLowerCase() == 'other' ||
        value.toLowerCase() == 'undefined') {
      return 'Live TV';
    }
    return value;
  }
}

/// Convenience alias to match old_lib imports
typedef Channel = ChannelModel;
