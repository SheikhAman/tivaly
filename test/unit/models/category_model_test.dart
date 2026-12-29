import 'package:flutter_getx_mvc_boilerplate/app/data/models/category_model.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('CategoryModel Tests', () {
    test('Predefined kCategories should have 8 categories', () {
      expect(kCategories.length, 8);
      expect(kCategories.any((c) => c.key == 'worldwide'), isTrue);
      expect(kCategories.any((c) => c.key == 'bangladesh'), isTrue);
      expect(kCategories.any((c) => c.key == 'movies'), isTrue);
      expect(kCategories.any((c) => c.key == 'sports'), isTrue);
      expect(kCategories.any((c) => c.key == 'news'), isTrue);
      expect(kCategories.any((c) => c.key == 'kids'), isTrue);
      expect(kCategories.any((c) => c.key == 'music'), isTrue);
      expect(kCategories.any((c) => c.key == 'entertainment'), isTrue);
    });

    test('Serialization and deserialization', () {
      const category = CategoryModel(
        key: 'sports',
        label: 'Sports',
        emoji: '⚽',
        url: 'https://iptv-org.github.io/iptv/categories/sports.m3u',
      );

      final json = category.toJson();
      expect(json['key'], 'sports');
      expect(json['label'], 'Sports');

      final fromJson = CategoryModel.fromJson(json);
      expect(fromJson.key, category.key);
      expect(fromJson.label, category.label);
      expect(fromJson, category);
    });
  });
}
