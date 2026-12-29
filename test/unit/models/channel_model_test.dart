import 'package:flutter_getx_mvc_boilerplate/app/data/models/channel_model.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('ChannelModel Tests', () {
    test('Serialization and deserialization', () {
      final channel = ChannelModel(
        id: 'ch_1',
        name: 'BBC News',
        logoUrl: 'https://example.com/logo.png',
        streamUrl: 'https://example.com/stream.m3u8',
        group: 'News',
        tvgId: 'bbc.news',
        categoryKey: 'news',
      );

      final json = channel.toJson();
      expect(json['id'], 'ch_1');
      expect(json['name'], 'BBC News');
      expect(json['group'], 'News');

      final fromJson = ChannelModel.fromJson(json);
      expect(fromJson.id, channel.id);
      expect(fromJson.name, channel.name);
      expect(fromJson.streamUrl, channel.streamUrl);
      expect(fromJson, channel);
    });

    test('Equality based on ID', () {
      final c1 = ChannelModel(
        id: 'id_123',
        name: 'Channel A',
        logoUrl: '',
        streamUrl: 'url1',
        group: 'Group 1',
      );
      final c2 = ChannelModel(
        id: 'id_123',
        name: 'Channel B',
        logoUrl: '',
        streamUrl: 'url2',
        group: 'Group 2',
      );
      expect(c1, equals(c2));
      expect(c1.hashCode, equals(c2.hashCode));
    });
  });
}
