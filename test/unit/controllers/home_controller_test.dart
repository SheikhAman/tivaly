import 'package:flutter_getx_mvc_boilerplate/app/data/models/category_model.dart';
import 'package:flutter_getx_mvc_boilerplate/app/modules/home/controllers/home_controller.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('HomeController Tests', () {
    test('Loads 8 categories on initialization', () {
      final controller = HomeController();
      expect(controller.categories.length, equals(kCategories.length));
      expect(controller.categories.first.key, equals('worldwide'));
      controller.onClose();
    });
  });
}
