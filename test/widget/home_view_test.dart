import 'package:flutter/material.dart';
import 'package:flutter_getx_mvc_boilerplate/app/core/values/app_strings.dart';
import 'package:flutter_getx_mvc_boilerplate/app/data/models/category_model.dart';
import 'package:flutter_getx_mvc_boilerplate/app/data/providers/playlist_provider.dart';
import 'package:flutter_getx_mvc_boilerplate/app/modules/home/controllers/home_controller.dart';
import 'package:flutter_getx_mvc_boilerplate/app/modules/home/views/home_view.dart';
import 'package:flutter_getx_mvc_boilerplate/app/modules/home/widgets/category_card.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';

class _MockPlaylistProvider extends PlaylistProvider {
  @override
  Future<void> init() async {}

  @override
  Future<List<CategoryModel>> getCustomPlaylists() async => [];
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  tearDown(() {
    Get.reset();
  });

  testWidgets('HomeView renders IPTV categories grid', (WidgetTester tester) async {
    Get.put(HomeController(playlistProvider: _MockPlaylistProvider()));

    await tester.pumpWidget(
      GetMaterialApp(
        translations: AppStrings(),
        locale: const Locale('en', 'US'),
        home: const HomeView(),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byType(CategoryCard), findsWidgets);
    expect(find.text('Worldwide'), findsWidgets);
    expect(find.text('Sports'), findsWidgets);
    expect(find.text('Movies'), findsWidgets);
  });
}
