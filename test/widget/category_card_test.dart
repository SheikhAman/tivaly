import 'package:flutter/material.dart';
import 'package:flutter_getx_mvc_boilerplate/app/data/models/category_model.dart';
import 'package:flutter_getx_mvc_boilerplate/app/modules/home/widgets/category_card.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('CategoryCard displays emoji, label, and responds to tap',
      (WidgetTester tester) async {
    bool tapped = false;
    const category = CategoryModel(
      key: 'sports',
      label: 'Sports',
      emoji: '⚽',
      url: 'https://iptv-org.github.io/iptv/categories/sports.m3u',
    );

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: CategoryCard(
            category: category,
            onTap: () => tapped = true,
          ),
        ),
      ),
    );

    expect(find.text('Sports'), findsOneWidget);
    expect(find.text('⚽'), findsOneWidget);

    await tester.tap(find.byType(CategoryCard));
    expect(tapped, isTrue);
  });
}
