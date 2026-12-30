import 'package:charitysync/app/charity_sync_app.dart';
import 'package:charitysync/features/auth/domain/auth_repository.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('splash welcomes users and opens the app', (tester) async {
    await tester.pumpWidget(
      const CharitySyncApp(authRepository: _FakeAuthRepository()),
    );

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

  testWidgets('registration validates all fields and completes demo flow', (
    tester,
  ) async {
    await _openLogin(tester);

    await tester.ensureVisible(find.text('Create account'));
    await tester.tap(find.text('Create account'));
    await tester.pumpAndSettle();

    expect(find.text('Be part of\nthe good.'), findsOneWidget);
    await tester.ensureVisible(
      find.byKey(const ValueKey('registration-submit')),
    );
    await tester.tap(find.byKey(const ValueKey('registration-submit')));
    await tester.pumpAndSettle();

    expect(find.text('Enter your name'), findsOneWidget);
    expect(find.text('Enter your email address'), findsOneWidget);
    expect(find.text('Enter your phone number'), findsOneWidget);
    expect(find.text('Enter your password'), findsOneWidget);

    await tester.ensureVisible(
      find.byKey(const ValueKey('registration-name')),
    );
    await tester.enterText(
      find.byKey(const ValueKey('registration-name')),
      'Sam Neighbor',
    );
    await tester.ensureVisible(
      find.byKey(const ValueKey('registration-email')),
    );
    await tester.enterText(
      find.byKey(const ValueKey('registration-email')),
      'sam@example.org',
    );
    await tester.ensureVisible(
      find.byKey(const ValueKey('registration-phone')),
    );
    await tester.enterText(
      find.byKey(const ValueKey('registration-phone')),
      '202-555-0100',
    );
    await tester.ensureVisible(
      find.byKey(const ValueKey('registration-password')),
    );
    await tester.enterText(
      find.byKey(const ValueKey('registration-password')),
      'kindness123',
    );
    await tester.ensureVisible(
      find.byKey(const ValueKey('registration-submit')),
    );
    await tester.tap(find.byKey(const ValueKey('registration-submit')));
    await tester.pumpAndSettle();

    expect(find.text('Small acts, big impact.'), findsOneWidget);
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

  testWidgets('home dashboard adapts from a mobile list to a wide grid', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await _openApp(tester);
    expect(find.byType(SliverGrid), findsNothing);

    tester.view.physicalSize = const Size(1024, 900);
    await tester.pumpAndSettle();

    expect(find.byType(SliverGrid), findsOneWidget);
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
  await tester.pumpWidget(
    const CharitySyncApp(authRepository: _FakeAuthRepository()),
  );
  await tester.ensureVisible(
    find.byKey(const ValueKey('splash-get-started')),
  );
  await tester.tap(find.byKey(const ValueKey('splash-get-started')));
  await tester.pumpAndSettle();
}

class _FakeAuthRepository implements AuthRepository {
  const _FakeAuthRepository();

  @override
  bool get hasCurrentUser => false;

  @override
  Future<void> register({
    required String name,
    required String email,
    required String phoneNumber,
    required String password,
  }) async {}

  @override
  Future<void> signIn({
    required String email,
    required String password,
  }) async {}
}
