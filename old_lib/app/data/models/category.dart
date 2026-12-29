class Category {
  final String key;
  final String label;
  final String emoji;
  final String url;

  const Category({
    required this.key,
    required this.label,
    required this.emoji,
    required this.url,
  });
}

/// The 8 playlist sources requested.
const List<Category> kCategories = [
  Category(
    key: 'worldwide',
    label: 'Worldwide',
    emoji: '🌍',
    url: 'https://iptv-org.github.io/iptv/index.m3u',
  ),
  Category(
    key: 'bangladesh',
    label: 'Bangladesh',
    emoji: '🇧🇩',
    url: 'https://iptv-org.github.io/iptv/countries/bd.m3u',
  ),
  Category(
    key: 'movies',
    label: 'Movies',
    emoji: '🎬',
    url: 'https://iptv-org.github.io/iptv/categories/movies.m3u',
  ),
  Category(
    key: 'kids',
    label: 'Kids',
    emoji: '👶',
    url: 'https://iptv-org.github.io/iptv/categories/kids.m3u',
  ),
  Category(
    key: 'sports',
    label: 'Sports',
    emoji: '⚽',
    url: 'https://iptv-org.github.io/iptv/categories/sports.m3u',
  ),
  Category(
    key: 'news',
    label: 'News',
    emoji: '📰',
    url: 'https://iptv-org.github.io/iptv/categories/news.m3u',
  ),
  Category(
    key: 'music',
    label: 'Music',
    emoji: '🎵',
    url: 'https://iptv-org.github.io/iptv/categories/music.m3u',
  ),
  Category(
    key: 'entertainment',
    label: 'Entertainment',
    emoji: '📺',
    url: 'https://iptv-org.github.io/iptv/categories/entertainment.m3u',
  ),
];
