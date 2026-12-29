import 'package:flutter/material.dart';
import 'package:flutter_getx_mvc_boilerplate/app/core/widgets/glass_container.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('GlassContainer renders child with decoration', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: GlassContainer(
            padding: EdgeInsets.all(16),
            child: Text('Obsidian Glass Content'),
          ),
        ),
      ),
    );

    expect(find.text('Obsidian Glass Content'), findsOneWidget);
    expect(find.byType(GlassContainer), findsOneWidget);
  });
}
