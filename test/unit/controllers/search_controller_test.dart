import 'package:flutter_getx_mvc_boilerplate/app/data/models/channel_model.dart';
import 'package:flutter_getx_mvc_boilerplate/app/modules/search/controllers/search_controller.dart';
import 'package:flutter_getx_mvc_boilerplate/app/modules/search/providers/search_provider.dart';
import 'package:flutter_test/flutter_test.dart';

class MockSearchProvider extends SearchProvider {
  @override
  Future<List<ChannelModel>> searchChannels(String query) async {
    if (query.toLowerCase().contains('news')) {
      return [
        ChannelModel(
          id: '1',
          name: 'Global News',
          logoUrl: '',
          streamUrl: 'https://example.com/stream.m3u8',
          group: 'News',
        ),
      ];
    }
    return [];
  }
}

void main() {
  group('AppSearchController Tests', () {
    late AppSearchController controller;

    setUp(() {
      controller = AppSearchController(searchProvider: MockSearchProvider());
    });

    tearDown(() {
      controller.onClose();
    });

    test('Query change updates state', () {
      controller.onQueryChanged('sports');
      expect(controller.searchQuery.value, 'sports');
    });

    test('Clear search resets query and results', () {
      controller.onQueryChanged('news');
      controller.clearSearch();
      expect(controller.searchQuery.value, '');
      expect(controller.searchResults.isEmpty, isTrue);
      expect(controller.hasSearched.value, isFalse);
    });
  });
}
