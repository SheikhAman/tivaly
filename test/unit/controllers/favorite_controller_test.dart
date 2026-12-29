import 'package:flutter_getx_mvc_boilerplate/app/data/models/channel_model.dart';
import 'package:flutter_getx_mvc_boilerplate/app/data/providers/favorites_provider.dart';
import 'package:flutter_getx_mvc_boilerplate/app/modules/favorites/controllers/favorite_controller.dart';
import 'package:flutter_test/flutter_test.dart';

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
  group('FavoriteController Tests', () {
    late MockFavoritesProvider mockProvider;
    late FavoriteController controller;

    final testChannel = ChannelModel(
      id: 'ch_1',
      name: 'Discovery Channel',
      logoUrl: '',
      streamUrl: 'https://example.com/discovery.m3u8',
      group: 'Documentary',
    );

    setUp(() {
      mockProvider = MockFavoritesProvider();
      controller = FavoriteController(favoritesProvider: mockProvider);
    });

    test('Initial state is empty', () async {
      await controller.loadFavorites();
      expect(controller.favorites.isEmpty, isTrue);
      expect(controller.isFavorite(testChannel.id), isFalse);
    });

    test('Toggling adds and removes favorite', () async {
      await controller.toggleFavorite(testChannel);
      expect(controller.favorites.length, 1);
      expect(controller.isFavorite(testChannel.id), isTrue);

      await controller.toggleFavorite(testChannel);
      expect(controller.favorites.isEmpty, isTrue);
      expect(controller.isFavorite(testChannel.id), isFalse);
    });
  });
}
