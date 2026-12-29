import 'package:flutter/material.dart';
import 'package:flutter_getx_mvc_boilerplate/app/core/values/app_strings.dart';
import 'package:flutter_getx_mvc_boilerplate/app/data/models/category_model.dart';
import 'package:flutter_getx_mvc_boilerplate/app/data/models/channel_model.dart';
import 'package:flutter_getx_mvc_boilerplate/app/data/providers/favorites_provider.dart';
import 'package:flutter_getx_mvc_boilerplate/app/data/providers/iptv_provider.dart';
import 'package:flutter_getx_mvc_boilerplate/app/modules/channel/controllers/channel_controller.dart';
import 'package:flutter_getx_mvc_boilerplate/app/modules/channel/views/channel_view.dart';
import 'package:flutter_getx_mvc_boilerplate/app/modules/favorites/controllers/favorite_controller.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';

class MockIptvProvider extends IptvProvider {
  @override
  Future<void> init() async {}
  @override
  Future<List<ChannelModel>> getChannels(CategoryModel category,
      {bool forceRefresh = false}) async {
    return [
      ChannelModel(
        id: '1',
        name: 'Test Live Channel',
        logoUrl: '',
        streamUrl: 'https://example.com/test.m3u8',
        group: 'Test',
      ),
    ];
  }
}

class MockFavoritesProvider extends FavoritesProvider {
  @override
  Future<void> init() async {}
  @override
  Future<List<ChannelModel>> getAll() async => [];
  @override
  Future<bool> isFavorite(String channelId) async => false;
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  tearDown(() {
    Get.reset();
  });

  testWidgets(
      'ChannelView renders channels and reacts to search without Obx errors',
      (WidgetTester tester) async {
    final mockIptv = MockIptvProvider();
    final mockFav = MockFavoritesProvider();

    Get.put(FavoriteController(favoritesProvider: mockFav), permanent: true);
    final controller = ChannelController(iptvProvider: mockIptv);
    Get.put(controller);

    await tester.pumpWidget(
      GetMaterialApp(
        translations: AppStrings(),
        locale: const Locale('en', 'US'),
        home: const ChannelView(),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Test Live Channel'), findsOneWidget);
    expect(find.byType(TextField), findsOneWidget);

    // Enter search text
    await tester.enterText(find.byType(TextField), 'Test');
    await tester.pumpAndSettle();

    // Verify clear icon appears and can be tapped without any Obx error
    expect(find.byIcon(Icons.clear_rounded), findsOneWidget);
    await tester.tap(find.byIcon(Icons.clear_rounded));
    await tester.pumpAndSettle();

    expect(controller.searchQuery.value, isEmpty);
  });
}
