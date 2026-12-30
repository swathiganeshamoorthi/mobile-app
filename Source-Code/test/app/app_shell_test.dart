import 'package:charitysync/app/charity_sync_app.dart';
import 'package:charitysync/features/auth/domain/auth_repository.dart';
import 'package:charitysync/features/auth/domain/user_profile.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('splash welcomes users and opens the app', (tester) async {
    await tester.pumpWidget(
      CharitySyncApp(authRepository: _FakeAuthRepository()),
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

  testWidgets('projects page lists available causes and filters categories', (
    tester,
  ) async {
    await _openApp(tester);

    await tester.tap(find.text('Projects'));
    await tester.pumpAndSettle();

    expect(find.text('Donation projects'), findsOneWidget);
    expect(find.text('Open projects'), findsOneWidget);
    expect(find.text('4 available'), findsOneWidget);
    expect(find.text('School kits for every child'), findsOneWidget);
    expect(find.text('Care for rescued companions'), findsOneWidget);

    await tester.tap(find.text('Animals'));
    await tester.pumpAndSettle();

    expect(find.text('1 available'), findsOneWidget);
    expect(find.text('Care for rescued companions'), findsOneWidget);
    expect(find.text('School kits for every child'), findsNothing);
  });

  testWidgets('profile shows account details and logs the user out', (
    tester,
  ) async {
    final repository = _FakeAuthRepository();
    await _openLogin(tester, repository: repository);

    await tester.enterText(
      find.byKey(const ValueKey('login-email')),
      'sam@example.org',
    );
    await tester.enterText(
      find.byKey(const ValueKey('login-password')),
      'kindness123',
    );
    await tester.ensureVisible(find.byKey(const ValueKey('login-submit')));
    await tester.tap(find.byKey(const ValueKey('login-submit')));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Profile'));
    await tester.pumpAndSettle();

    expect(find.text('Sam Neighbor'), findsNWidgets(2));
    expect(find.text('sam@example.org'), findsNWidgets(2));
    expect(find.text('202-555-0100'), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('profile-logout')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('profile-confirm-logout')));
    await tester.pumpAndSettle();

    expect(repository.hasCurrentUser, isFalse);
    expect(find.text('Welcome to a\nkinder kind of giving.'), findsOneWidget);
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

Future<void> _openLogin(
  WidgetTester tester, {
  _FakeAuthRepository? repository,
}) async {
  await tester.pumpWidget(
    CharitySyncApp(authRepository: repository ?? _FakeAuthRepository()),
  );
  await tester.ensureVisible(
    find.byKey(const ValueKey('splash-get-started')),
  );
  await tester.tap(find.byKey(const ValueKey('splash-get-started')));
  await tester.pumpAndSettle();
}

class _FakeAuthRepository implements AuthRepository {
  bool _isSignedIn = false;

  @override
  bool get hasCurrentUser => _isSignedIn;

  @override
  Future<UserProfile> getCurrentUserProfile() async {
    return const UserProfile(
      displayName: 'Sam Neighbor',
      email: 'sam@example.org',
      phoneNumber: '202-555-0100',
    );
  }

  @override
  Future<void> register({
    required String name,
    required String email,
    required String phoneNumber,
    required String password,
  }) async {
    _isSignedIn = true;
  }

  @override
  Future<void> signIn({
    required String email,
    required String password,
  }) async {
    _isSignedIn = true;
  }

  @override
  Future<void> signOut() async {
    _isSignedIn = false;
  }
}
