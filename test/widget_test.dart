import 'package:flutter_getx_mvc_boilerplate/app/core/network/api_constants.dart';
import 'package:flutter_getx_mvc_boilerplate/app/core/utils/formatters.dart';
import 'package:flutter_getx_mvc_boilerplate/app/core/utils/validators.dart';
import 'package:flutter_getx_mvc_boilerplate/app/data/models/category_model.dart';
import 'package:flutter_getx_mvc_boilerplate/app/data/models/channel_model.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('Core Unit Tests', () {
    test('ApiConstants demo credentials', () {
      expect(ApiConstants.demoOtp, '112345');
      expect(ApiConstants.baseUrl, isNotEmpty);
    });

    test('Validators validation rules', () {
      expect(Validators.required(''), isNotNull);
      expect(Validators.required('Valid text'), isNull);

      expect(Validators.email('invalid-email'), isNotNull);
      expect(Validators.email('valid@fluttercore.dev'), isNull);

      expect(Validators.phone('123'), isNotNull);
      expect(Validators.phone('+15551234567'), isNull);

      expect(Validators.password('123'), isNotNull);
      expect(Validators.password('secret123'), isNull);

      expect(Validators.otp('123'), isNotNull);
      expect(Validators.otp('112345'), isNull);
    });

    test('Formatters data formatting', () {
      expect(Formatters.capitalize('hello'), 'Hello');
      expect(Formatters.compactNumber(1500), '1.5K');
      expect(Formatters.maskPhone('+15551234567'), startsWith('+15'));
    });

    test('CategoryModel verification', () {
      const category = CategoryModel(
        key: 'sports',
        label: 'Sports',
        emoji: '⚽',
        url: 'https://example.com/sports.m3u',
      );
      final json = category.toJson();
      expect(json['key'], 'sports');
      expect(json['label'], 'Sports');
      expect(CategoryModel.fromJson(json), category);
    });

    test('ChannelModel verification', () {
      final channel = ChannelModel(
        id: '1',
        name: 'Sky Sports',
        logoUrl: '',
        streamUrl: 'https://example.com/live.m3u8',
        group: 'Sports',
      );
      final json = channel.toJson();
      expect(json['id'], '1');
      expect(json['name'], 'Sky Sports');
      expect(ChannelModel.fromJson(json), channel);
    });
  });
}
