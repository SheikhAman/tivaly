class CategoryModel {
  final String key;
  final String label;
  final String emoji;
  final String url;

  const CategoryModel({
    required this.key,
    required this.label,
    required this.emoji,
    required this.url,
  });

  factory CategoryModel.fromJson(Map<String, dynamic> json) => CategoryModel(
        key: json['key'] as String? ?? '',
        label: json['label'] as String? ?? '',
        emoji: json['emoji'] as String? ?? '📺',
        url: json['url'] as String? ?? '',
      );

  Map<String, dynamic> toJson() => {
        'key': key,
        'label': label,
        'emoji': emoji,
        'url': url,
      };

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is CategoryModel &&
          runtimeType == other.runtimeType &&
          key == other.key;

  @override
  int get hashCode => key.hashCode;
}

/// Convenience alias to match old_lib imports
typedef Category = CategoryModel;

/// The 8 primary IPTV playlist sources
const List<CategoryModel> kCategories = [
  CategoryModel(
    key: 'worldwide',
    label: 'Worldwide',
    emoji: '🌍',
    url: 'https://iptv-org.github.io/iptv/index.m3u',
  ),
  CategoryModel(
    key: 'bangladesh',
    label: 'Bangladesh',
    emoji: '🇧🇩',
    url: 'https://iptv-org.github.io/iptv/countries/bd.m3u',
  ),
  CategoryModel(
    key: 'movies',
    label: 'Movies',
    emoji: '🎬',
    url: 'https://iptv-org.github.io/iptv/categories/movies.m3u',
  ),
  CategoryModel(
    key: 'kids',
    label: 'Kids',
    emoji: '👶',
    url: 'https://iptv-org.github.io/iptv/categories/kids.m3u',
  ),
  CategoryModel(
    key: 'sports',
    label: 'Sports',
    emoji: '⚽',
    url: 'https://iptv-org.github.io/iptv/categories/sports.m3u',
  ),
  CategoryModel(
    key: 'news',
    label: 'News',
    emoji: '📰',
    url: 'https://iptv-org.github.io/iptv/categories/news.m3u',
  ),
  CategoryModel(
    key: 'music',
    label: 'Music',
    emoji: '🎵',
    url: 'https://iptv-org.github.io/iptv/categories/music.m3u',
  ),
  CategoryModel(
    key: 'entertainment',
    label: 'Entertainment',
    emoji: '📺',
    url: 'https://iptv-org.github.io/iptv/categories/entertainment.m3u',
  ),
  CategoryModel(
    key: 'india',
    label: 'India',
    emoji: '🇮🇳',
    url: 'https://iptv-org.github.io/iptv/countries/in.m3u',
  ),
  CategoryModel(
    key: 'pakistan',
    label: 'Pakistan',
    emoji: '🇵🇰',
    url: 'https://iptv-org.github.io/iptv/countries/pk.m3u',
  ),
  CategoryModel(
    key: 'uk',
    label: 'UK TV',
    emoji: '🇬🇧',
    url: 'https://iptv-org.github.io/iptv/countries/uk.m3u',
  ),
  CategoryModel(
    key: 'usa',
    label: 'USA TV',
    emoji: '🇺🇸',
    url: 'https://iptv-org.github.io/iptv/countries/us.m3u',
  ),
  CategoryModel(
    key: 'documentary',
    label: 'Documentary',
    emoji: '🎥',
    url: 'https://iptv-org.github.io/iptv/categories/documentary.m3u',
  ),
  CategoryModel(
    key: 'animation',
    label: 'Animation',
    emoji: '🎨',
    url: 'https://iptv-org.github.io/iptv/categories/animation.m3u',
  ),
];
