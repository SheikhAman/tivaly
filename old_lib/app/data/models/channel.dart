class Channel {
  final String id;
  final String name;
  final String logoUrl;
  final String streamUrl;
  final String group;
  final String? tvgId;
  final String? categoryKey;

  Channel({
    required this.id,
    required this.name,
    required this.logoUrl,
    required this.streamUrl,
    required this.group,
    this.tvgId,
    this.categoryKey,
  });

  factory Channel.fromJson(Map<String, dynamic> json) => Channel(
        id: json['id'] as String,
        name: json['name'] as String,
        logoUrl: json['logoUrl'] as String? ?? '',
        streamUrl: json['streamUrl'] as String,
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
  bool operator ==(Object other) => other is Channel && other.id == id;

  @override
  int get hashCode => id.hashCode;
}
