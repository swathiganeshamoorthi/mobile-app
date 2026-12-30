import 'package:charitysync/app/charity_sync_app.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('home screen filters causes by category and search', (
    tester,
  ) async {
    await tester.pumpWidget(const CharitySyncApp());

    expect(find.text('School kits for every child'), findsOneWidget);
    expect(find.text('Grow a neighborhood garden'), findsOneWidget);

    await tester.ensureVisible(find.text('Environment'));
    await tester.tap(find.text('Environment'));
    await tester.pumpAndSettle();

    expect(find.text('Grow a neighborhood garden'), findsOneWidget);
    expect(find.text('School kits for every child'), findsNothing);

    await tester.tap(find.text('All'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).first, 'animal');
    await tester.pumpAndSettle();

    expect(find.text('Care for rescued companions'), findsOneWidget);
    expect(find.text('School kits for every child'), findsNothing);
  });

  testWidgets('saved causes are available from the Saved tab', (tester) async {
    await tester.pumpWidget(const CharitySyncApp());

    await tester.ensureVisible(
      find.byKey(const ValueKey('save-school-kits')),
    );
    await tester.tap(find.byKey(const ValueKey('save-school-kits')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Saved'));
    await tester.pumpAndSettle();

    expect(find.text('School kits for every child'), findsOneWidget);
  });
}
