import 'package:flutter/material.dart';
import 'package:flutter_getx_mvc_boilerplate/app/data/models/channel_model.dart';
import 'package:flutter_getx_mvc_boilerplate/app/data/providers/favorites_provider.dart';
import 'package:flutter_getx_mvc_boilerplate/app/modules/channel/widgets/channel_tile.dart';
import 'package:flutter_getx_mvc_boilerplate/app/modules/favorites/controllers/favorite_controller.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';

class MockFavoritesProvider extends FavoritesProvider {
  final List<ChannelModel> storage = [];
  @override
  Future<void> init() async {}
  @override
  Future<List<ChannelModel>> getAll() async => List.from(storage);
  @override
  Future<bool> isFavorite(String channelId) async =>
      storage.any((c) => c.id == channelId);
  @override
  Future<void> toggle(ChannelModel channel) async {
    if (storage.any((c) => c.id == channel.id)) {
      storage.removeWhere((c) => c.id == channel.id);
    } else {
      storage.add(channel);
    }
  }
}

void main() {
  tearDown(() {
    Get.reset();
  });

  testWidgets('ChannelTile renders channel info and handles favorite toggle',
      (WidgetTester tester) async {
    final mock = MockFavoritesProvider();
    Get.put(FavoriteController(favoritesProvider: mock), permanent: true);

    bool tapped = false;
    final channel = ChannelModel(
      id: 'ch_1',
      name: 'BBC World News',
      logoUrl: '',
      streamUrl: 'https://example.com/stream.m3u8',
      group: 'News',
    );

    await tester.pumpWidget(
      GetMaterialApp(
        home: Scaffold(
          body: ChannelTile(
            channel: channel,
            onTap: () => tapped = true,
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('BBC World News'), findsOneWidget);
    expect(find.text('News'), findsOneWidget);

    await tester.tap(find.text('BBC World News'));
    expect(tapped, isTrue);

    // Tap favorite icon
    await tester.tap(find.byType(IconButton));
    await tester.pumpAndSettle();
    expect(mock.storage.length, 1);
  });
}
