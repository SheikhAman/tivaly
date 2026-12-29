import 'package:flutter/material.dart';
import 'package:flutter_getx_mvc_boilerplate/app/core/values/app_strings.dart';
import 'package:flutter_getx_mvc_boilerplate/app/data/models/channel_model.dart';
import 'package:flutter_getx_mvc_boilerplate/app/data/providers/favorites_provider.dart';
import 'package:flutter_getx_mvc_boilerplate/app/modules/channel/widgets/channel_tile.dart';
import 'package:flutter_getx_mvc_boilerplate/app/modules/favorites/controllers/favorite_controller.dart';
import 'package:flutter_getx_mvc_boilerplate/app/modules/favorites/views/favorites_view.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';

class MockFavoritesProvider extends FavoritesProvider {
  final List<ChannelModel> storage;
  MockFavoritesProvider({this.storage = const []});
  @override
  Future<void> init() async {}
  @override
  Future<List<ChannelModel>> getAll() async => List.from(storage);
  @override
  Future<bool> isFavorite(String channelId) async =>
      storage.any((c) => c.id == channelId);
  @override
  Future<void> toggle(ChannelModel channel) async {}
}

void main() {
  tearDown(() {
    Get.reset();
  });

  testWidgets('FavoritesView shows empty state when no favorites exist',
      (WidgetTester tester) async {
    final mock = MockFavoritesProvider(storage: []);
    Get.put(FavoriteController(favoritesProvider: mock), permanent: true);

    await tester.pumpWidget(
      GetMaterialApp(
        translations: AppStrings(),
        locale: const Locale('en', 'US'),
        home: const FavoritesView(showAppBar: true),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byType(ChannelTile), findsNothing);
  });

  testWidgets('FavoritesView displays list of channels when favorites exist',
      (WidgetTester tester) async {
    final channel = ChannelModel(
      id: 'fav_1',
      name: 'Sky Sports',
      logoUrl: '',
      streamUrl: 'https://example.com/sky.m3u8',
      group: 'Sports',
    );
    final mock = MockFavoritesProvider(storage: [channel]);
    Get.put(FavoriteController(favoritesProvider: mock), permanent: true);

    await tester.pumpWidget(
      GetMaterialApp(
        translations: AppStrings(),
        locale: const Locale('en', 'US'),
        home: const FavoritesView(showAppBar: true),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byType(ChannelTile), findsOneWidget);
    expect(find.text('Sky Sports'), findsOneWidget);
  });
}
