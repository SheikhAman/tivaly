import 'package:flutter_getx_mvc_boilerplate/app/data/helpers/m3u_parser.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('M3uParser Tests', () {
    test('Parses valid M3U playlist content', () {
      const sampleM3u = '''
#EXTM3U
#EXTINF:-1 tvg-id="cnn.us" tvg-logo="https://example.com/cnn.png" group-title="News",CNN News
https://example.com/cnn/live.m3u8
#EXTINF:-1 tvg-id="espn.us" tvg-logo="https://example.com/espn.png" group-title="Sports",ESPN
https://example.com/espn/live.m3u8
''';

      final channels = M3uParser.parse(sampleM3u, categoryKey: 'test');
      expect(channels.length, 2);

      expect(channels[0].name, 'CNN News');
      expect(channels[0].id, 'cnn.us');
      expect(channels[0].logoUrl, 'https://example.com/cnn.png');
      expect(channels[0].group, 'News');
      expect(channels[0].streamUrl, 'https://example.com/cnn/live.m3u8');
      expect(channels[0].categoryKey, 'test');

      expect(channels[1].name, 'ESPN');
      expect(channels[1].id, 'espn.us');
      expect(channels[1].group, 'Sports');
    });

    test('Ignores metadata directives and comments', () {
      const sampleWithDirectives = '''
#EXTM3U
#EXTVLCOPT:http-user-agent=Mozilla
#EXTGRP:Music

#EXTINF:-1,MTV Music
https://example.com/mtv.m3u8
''';

      final channels = M3uParser.parse(sampleWithDirectives);
      expect(channels.length, 1);
      expect(channels[0].name, 'MTV Music');
      expect(channels[0].streamUrl, 'https://example.com/mtv.m3u8');
    });

    test('Generates deterministic stable ID when tvg-id is missing', () {
      const sample = '''
#EXTM3U
#EXTINF:-1,Channel A
https://example.com/a.m3u8
''';
      final first = M3uParser.parse(sample);
      final second = M3uParser.parse(sample);
      expect(first[0].id, startsWith('ch_'));
      expect(first[0].id, second[0].id);
    });
  });
}
