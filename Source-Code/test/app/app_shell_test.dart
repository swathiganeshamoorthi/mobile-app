import 'package:charitysync/app/charity_sync_app.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('splash welcomes users and opens the app', (tester) async {
    await tester.pumpWidget(const CharitySyncApp());

    expect(find.text('CharitySync', findRichText: true), findsOneWidget);
    expect(find.text('Welcome to a\nkinder kind of giving.'), findsOneWidget);

    await tester.ensureVisible(
      find.byKey(const ValueKey('splash-get-started')),
    );
    await tester.tap(find.byKey(const ValueKey('splash-get-started')));
    await tester.pumpAndSettle();

    expect(find.text('Welcome back'), findsOneWidget);
    expect(find.byKey(const ValueKey('login-email')), findsOneWidget);
    expect(find.byKey(const ValueKey('login-password')), findsOneWidget);
  });

  testWidgets('login validates input and toggles password visibility', (
    tester,
  ) async {
    await _openLogin(tester);

    await tester.ensureVisible(find.byKey(const ValueKey('login-submit')));
    await tester.tap(find.byKey(const ValueKey('login-submit')));
    await tester.pumpAndSettle();

    expect(find.text('Enter your email address'), findsOneWidget);
    expect(find.text('Enter your password'), findsOneWidget);

    await tester.ensureVisible(find.byKey(const ValueKey('login-email')));
    await tester.enterText(
      find.byKey(const ValueKey('login-email')),
      'not-an-email',
    );
    await tester.ensureVisible(find.byKey(const ValueKey('login-password')));
    await tester.enterText(
      find.byKey(const ValueKey('login-password')),
      'short',
    );
    await tester.ensureVisible(find.byKey(const ValueKey('login-submit')));
    await tester.tap(find.byKey(const ValueKey('login-submit')));
    await tester.pumpAndSettle();

    expect(find.text('Enter a valid email address'), findsOneWidget);
    expect(find.text('Use at least 8 characters'), findsOneWidget);

    await tester.ensureVisible(
      find.byKey(const ValueKey('login-password-visibility')),
    );
    await tester.tap(find.byKey(const ValueKey('login-password-visibility')));
    await tester.pump();
    expect(
      tester.widget<TextFormField>(
        find.byKey(const ValueKey('login-password')),
      ).obscureText,
      isFalse,
    );
  });

  testWidgets('home screen filters causes by category and search', (
    tester,
  ) async {
    await _openApp(tester);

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
    await _openApp(tester);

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

Future<void> _openApp(WidgetTester tester) async {
  await _openLogin(tester);
  await tester.ensureVisible(find.byKey(const ValueKey('login-email')));
  await tester.enterText(
    find.byKey(const ValueKey('login-email')),
    'neighbor@example.com',
  );
  await tester.ensureVisible(find.byKey(const ValueKey('login-password')));
  await tester.enterText(
    find.byKey(const ValueKey('login-password')),
    'kindness123',
  );
  await tester.ensureVisible(find.byKey(const ValueKey('login-submit')));
  await tester.tap(find.byKey(const ValueKey('login-submit')));
  await tester.pumpAndSettle();
}

Future<void> _openLogin(WidgetTester tester) async {
  await tester.pumpWidget(const CharitySyncApp());
  await tester.ensureVisible(
    find.byKey(const ValueKey('splash-get-started')),
  );
  await tester.tap(find.byKey(const ValueKey('splash-get-started')));
  await tester.pumpAndSettle();
}
