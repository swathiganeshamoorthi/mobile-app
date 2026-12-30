import 'dart:async';

import 'package:charitysync/app/charity_sync_app.dart';
import 'package:charitysync/features/auth/domain/auth_repository.dart';
import 'package:charitysync/features/auth/domain/user_profile.dart';
import 'package:charitysync/features/causes/domain/cause.dart';
import 'package:charitysync/features/donations/domain/donation_pledge.dart';
import 'package:charitysync/features/donations/domain/donation_repository.dart';
import 'package:charitysync/features/expenses/domain/expense_entry.dart';
import 'package:charitysync/features/expenses/domain/expense_repository.dart';
import 'package:charitysync/features/projects/domain/project_repository.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('splash welcomes users and opens the app', (tester) async {
    await tester.pumpWidget(
      CharitySyncApp(
        authRepository: _FakeAuthRepository(),
        projectRepository: _FakeProjectRepository(),
        donationRepository: _FakeDonationRepository(),
        expenseRepository: _FakeExpenseRepository(),
      ),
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

  testWidgets('donation form saves a validated pledge to its repository', (
    tester,
  ) async {
    final donationRepository = _FakeDonationRepository();
    await _openApp(tester, donationRepository: donationRepository);

    await tester.ensureVisible(find.text('Support this cause').first);
    await tester.tap(find.text('Support this cause').first);
    await tester.pumpAndSettle();

    expect(find.text('Donation details'), findsOneWidget);
    expect(find.text('School kits for every child'), findsOneWidget);
    expect(find.text('Bright Futures Collective'), findsOneWidget);
    expect(find.byKey(const ValueKey('donation-donor-name')), findsOneWidget);
    expect(find.byKey(const ValueKey('donation-amount')), findsOneWidget);
    expect(find.byKey(const ValueKey('donation-date')), findsOneWidget);

    await tester.ensureVisible(find.byKey(const ValueKey('donation-save')));
    await tester.tap(find.byKey(const ValueKey('donation-save')));
    await tester.pumpAndSettle();
    expect(find.text('Enter the donor name'), findsOneWidget);
    expect(find.text('Enter a donation amount'), findsOneWidget);

    await tester.ensureVisible(
      find.byKey(const ValueKey('donation-donor-name')),
    );
    await tester.enterText(
      find.byKey(const ValueKey('donation-donor-name')),
      'Sam Neighbor',
    );
    await tester.ensureVisible(
      find.byKey(const ValueKey('donation-amount')),
    );
    await tester.enterText(
      find.byKey(const ValueKey('donation-amount')),
      '25.50',
    );
    await tester.ensureVisible(find.byKey(const ValueKey('donation-save')));
    await tester.tap(find.byKey(const ValueKey('donation-save')));
    await tester.pumpAndSettle();

    expect(donationRepository.lastPledge?.donorName, 'Sam Neighbor');
    expect(donationRepository.lastPledge?.amountCents, 2550);
    expect(donationRepository.lastPledge?.project.id, 'school-kits');
    expect(
      donationRepository.lastPledge?.donationDate,
      DateUtils.dateOnly(DateTime.now()),
    );
    expect(
      find.text('Donation pledge saved. No payment was processed.'),
      findsOneWidget,
    );
  });

  testWidgets('history lists the signed-in user donation pledges', (
    tester,
  ) async {
    final donationRepository = _FakeDonationRepository()
      ..pledges.add(
        DonationPledge(
          id: 'pledge-1',
          donorName: 'Sam Neighbor',
          amountCents: 2550,
          currency: 'USD',
          donationDate: DateTime(2026, 12, 20),
          projectId: 'school-kits',
          projectTitle: 'School kits for every child',
          projectOrganization: 'Bright Futures Collective',
          projectCategory: 'Education',
          status: 'pledged',
        ),
      );
    await _openApp(tester, donationRepository: donationRepository);

    await tester.tap(find.text('History'));
    await tester.pumpAndSettle();

    expect(find.text('Donation history'), findsOneWidget);
    expect(find.text('School kits for every child'), findsOneWidget);
    expect(find.text('USD 25.50'), findsOneWidget);
    expect(find.text('Pledged'), findsOneWidget);
    expect(
      find.text(
        'Review the pledges you have saved. These are not processed payments.',
      ),
      findsOneWidget,
    );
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
    expect(find.byKey(const ValueKey('admin-projects-open')), findsNothing);
    expect(find.byKey(const ValueKey('admin-expenses-open')), findsNothing);
    expect(
      find.byKey(const ValueKey('admin-expense-history-open')),
      findsNothing,
    );
    expect(
      find.byKey(const ValueKey('admin-project-summary-open')),
      findsNothing,
    );

    await tester.ensureVisible(find.byKey(const ValueKey('profile-logout')));
    await tester.tap(find.byKey(const ValueKey('profile-logout')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('profile-confirm-logout')));
    await tester.pumpAndSettle();

    expect(repository.hasCurrentUser, isFalse);
    expect(find.text('Welcome to a\nkinder kind of giving.'), findsOneWidget);
  });

  testWidgets('administrators can publish a donation project', (tester) async {
    final authRepository = _FakeAuthRepository(isAdmin: true);
    final projectRepository = _FakeProjectRepository();
    addTearDown(projectRepository.dispose);
    await _openLogin(
      tester,
      repository: authRepository,
      projectRepository: projectRepository,
    );

    await _signIn(tester);
    await tester.tap(find.text('Profile'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(
      find.byKey(const ValueKey('admin-projects-open')),
    );
    await tester.tap(find.byKey(const ValueKey('admin-projects-open')));
    await tester.pumpAndSettle();

    expect(find.text('Create a project'), findsOneWidget);
    await tester.enterText(
      find.byKey(const ValueKey('admin-project-title')),
      'Books for local readers',
    );
    await tester.ensureVisible(
      find.byKey(const ValueKey('admin-project-organization')),
    );
    await tester.enterText(
      find.byKey(const ValueKey('admin-project-organization')),
      'Reading Together',
    );
    await tester.ensureVisible(
      find.byKey(const ValueKey('admin-project-description')),
    );
    await tester.enterText(
      find.byKey(const ValueKey('admin-project-description')),
      'Provide books and learning kits to students in our neighborhood.',
    );
    await tester.ensureVisible(
      find.byKey(const ValueKey('admin-project-goal')),
    );
    await tester.enterText(
      find.byKey(const ValueKey('admin-project-goal')),
      '5000',
    );
    await tester.ensureVisible(
      find.byKey(const ValueKey('admin-project-submit')),
    );
    await tester.tap(find.byKey(const ValueKey('admin-project-submit')));
    await tester.pumpAndSettle();

    expect(
      projectRepository.lastCreatedProject?.title,
      'Books for local readers',
    );
    expect(projectRepository.lastCreatedProject?.goal, 5000);
    expect(projectRepository.lastCreatedProject?.raised, 0);

    await tester.tap(find.text('Projects'));
    await tester.pumpAndSettle();
    expect(find.text('Books for local readers'), findsOneWidget);
  });

  testWidgets('administrators can record a project expense', (tester) async {
    final authRepository = _FakeAuthRepository(isAdmin: true);
    final projectRepository = _FakeProjectRepository();
    addTearDown(projectRepository.dispose);
    await projectRepository.createProject(
      title: 'Community garden supplies',
      organization: 'Neighbors Grow',
      category: 'Community',
      description: 'Tools and soil for a shared neighborhood garden.',
      goal: 3000,
      daysLeft: 30,
    );
    final expenseRepository = _FakeExpenseRepository();
    await _openLogin(
      tester,
      repository: authRepository,
      projectRepository: projectRepository,
      expenseRepository: expenseRepository,
    );
    await _signIn(tester);
    await tester.tap(find.text('Profile'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(
      find.byKey(const ValueKey('admin-expenses-open')),
    );
    await tester.tap(find.byKey(const ValueKey('admin-expenses-open')));
    await tester.pumpAndSettle();

    expect(find.text('Record an expense'), findsOneWidget);
    await tester.ensureVisible(
      find.byKey(const ValueKey('admin-expense-submit')),
    );
    await tester.tap(find.byKey(const ValueKey('admin-expense-submit')));
    await tester.pumpAndSettle();
    expect(find.text('Enter an expense amount'), findsOneWidget);
    expect(find.text('Enter the vendor or recipient'), findsOneWidget);

    await tester.ensureVisible(
      find.byKey(const ValueKey('admin-expense-amount')),
    );
    await tester.enterText(
      find.byKey(const ValueKey('admin-expense-amount')),
      '82.45',
    );
    await tester.ensureVisible(
      find.byKey(const ValueKey('admin-expense-vendor')),
    );
    await tester.enterText(
      find.byKey(const ValueKey('admin-expense-vendor')),
      'Greenway Supplies',
    );
    await tester.ensureVisible(
      find.byKey(const ValueKey('admin-expense-description')),
    );
    await tester.enterText(
      find.byKey(const ValueKey('admin-expense-description')),
      'Purchased soil and hand tools for the garden.',
    );
    await tester.ensureVisible(
      find.byKey(const ValueKey('admin-expense-submit')),
    );
    await tester.tap(find.byKey(const ValueKey('admin-expense-submit')));
    await tester.pumpAndSettle();

    expect(
      expenseRepository.lastExpense?.project.title,
      'Community garden supplies',
    );
    expect(expenseRepository.lastExpense?.amountCents, 8245);
    expect(expenseRepository.lastExpense?.vendor, 'Greenway Supplies');
    expect(
      expenseRepository.lastExpense?.description,
      'Purchased soil and hand tools for the garden.',
    );
    expect(
      expenseRepository.lastExpense?.expenseDate,
      DateUtils.dateOnly(DateTime.now()),
    );
    expect(find.text('Expense recorded successfully.'), findsOneWidget);
  });

  testWidgets('administrators can view project expense history', (
    tester,
  ) async {
    final expenseRepository = _FakeExpenseRepository()
      ..expenses.add(
        ExpenseEntry(
          id: 'expense-1',
          projectId: 'garden',
          projectTitle: 'Community garden supplies',
          amountCents: 8245,
          currency: 'USD',
          expenseDate: DateTime(2026, 12, 20),
          vendor: 'Greenway Supplies',
          description: 'Purchased soil and hand tools for the garden.',
        ),
      );
    await _openLogin(
      tester,
      repository: _FakeAuthRepository(isAdmin: true),
      expenseRepository: expenseRepository,
    );
    await _signIn(tester);
    await tester.tap(find.text('Profile'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(
      find.byKey(const ValueKey('admin-expense-history-open')),
    );
    await tester.tap(find.byKey(const ValueKey('admin-expense-history-open')));
    await tester.pumpAndSettle();

    expect(find.text('Expense history'), findsOneWidget);
    expect(find.text('Community garden supplies'), findsOneWidget);
    expect(find.text('USD 82.45'), findsOneWidget);
    expect(find.text('Greenway Supplies'), findsOneWidget);
    expect(
      find.text('Purchased soil and hand tools for the garden.'),
      findsOneWidget,
    );
  });

  testWidgets('administrators can view donation and expense totals', (
    tester,
  ) async {
    final donationRepository = _FakeDonationRepository()
      ..pledges.add(
        DonationPledge(
          id: 'pledge-summary',
          donorName: 'Sam Neighbor',
          amountCents: 3050,
          currency: 'USD',
          donationDate: DateTime(2026, 12, 20),
          projectId: 'garden',
          projectTitle: 'Community garden supplies',
          projectOrganization: 'Neighbors Grow',
          projectCategory: 'Community',
          status: 'pledged',
        ),
      );
    final expenseRepository = _FakeExpenseRepository()
      ..expenses.add(
        ExpenseEntry(
          id: 'expense-summary',
          projectId: 'garden',
          projectTitle: 'Community garden supplies',
          amountCents: 825,
          currency: 'USD',
          expenseDate: DateTime(2026, 12, 21),
          vendor: 'Greenway Supplies',
          description: 'Soil and tools',
        ),
      );
    await _openLogin(
      tester,
      repository: _FakeAuthRepository(isAdmin: true),
      donationRepository: donationRepository,
      expenseRepository: expenseRepository,
    );
    await _signIn(tester);
    await tester.tap(find.text('Profile'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(
      find.byKey(const ValueKey('admin-project-summary-open')),
    );
    await tester.tap(find.byKey(const ValueKey('admin-project-summary-open')));
    await tester.pumpAndSettle();

    expect(find.text('Project summary'), findsOneWidget);
    expect(find.text('Total pledged'), findsOneWidget);
    expect(find.text('USD 30.50'), findsOneWidget);
    expect(find.text('Total expenses'), findsOneWidget);
    expect(find.text('USD 8.25'), findsOneWidget);
    await tester.drag(find.byType(ListView).last, const Offset(0, -500));
    await tester.pumpAndSettle();
    expect(find.text('Community garden supplies'), findsOneWidget);
    expect(find.text('USD 30.50'), findsNWidgets(2));
    expect(find.text('USD 8.25'), findsNWidgets(2));
    expect(
      find.text(
        'Pledges are saved intentions; no payments have been processed.',
      ),
      findsOneWidget,
    );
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

Future<void> _openApp(
  WidgetTester tester, {
  _FakeDonationRepository? donationRepository,
}) async {
  await _openLogin(tester, donationRepository: donationRepository);
  await _signIn(tester);
}

Future<void> _signIn(WidgetTester tester) async {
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
  _FakeProjectRepository? projectRepository,
  _FakeDonationRepository? donationRepository,
  _FakeExpenseRepository? expenseRepository,
}) async {
  await tester.pumpWidget(
    CharitySyncApp(
      authRepository: repository ?? _FakeAuthRepository(),
      projectRepository: projectRepository ?? _FakeProjectRepository(),
      donationRepository: donationRepository ?? _FakeDonationRepository(),
      expenseRepository: expenseRepository ?? _FakeExpenseRepository(),
    ),
  );
  await tester.ensureVisible(
    find.byKey(const ValueKey('splash-get-started')),
  );
  await tester.tap(find.byKey(const ValueKey('splash-get-started')));
  await tester.pumpAndSettle();
}

class _FakeAuthRepository implements AuthRepository {
  _FakeAuthRepository({this.isAdmin = false});

  final bool isAdmin;
  bool _isSignedIn = false;

  @override
  bool get hasCurrentUser => _isSignedIn;

  @override
  Future<bool> isCurrentUserAdmin() async => isAdmin;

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

class _FakeProjectRepository implements ProjectRepository {
  final _projectsController = StreamController<List<Cause>>.broadcast();
  final List<Cause> _createdProjects = [];

  Cause? get lastCreatedProject =>
      _createdProjects.isEmpty ? null : _createdProjects.last;

  @override
  Stream<List<Cause>> watchAvailableProjects() async* {
    yield List.unmodifiable(_createdProjects);
    yield* _projectsController.stream;
  }

  @override
  Future<void> createProject({
    required String title,
    required String organization,
    required String category,
    required String description,
    required int goal,
    required int daysLeft,
  }) async {
    final project = Cause(
      id: 'created-${_createdProjects.length}',
      title: title,
      organization: organization,
      category: category,
      description: description,
      goal: goal,
      raised: 0,
      daysLeft: daysLeft,
      icon: Icons.volunteer_activism_rounded,
      color: const Color(0xFFEAF2FF),
    );
    _createdProjects.add(project);
    _projectsController.add(List.unmodifiable(_createdProjects));
  }

  Future<void> dispose() => _projectsController.close();
}

class _FakeDonationRepository implements DonationRepository {
  _CapturedPledge? lastPledge;
  final List<DonationPledge> pledges = [];

  @override
  Stream<List<DonationPledge>> watchPledges() async* {
    yield List.unmodifiable(pledges);
  }

  @override
  Stream<List<DonationPledge>> watchPledgesForAdmin() async* {
    yield List.unmodifiable(pledges);
  }

  @override
  Future<void> createPledge({
    required String donorName,
    required int amountCents,
    required DateTime donationDate,
    required Cause project,
  }) async {
    lastPledge = _CapturedPledge(
      donorName: donorName,
      amountCents: amountCents,
      donationDate: donationDate,
      project: project,
    );
  }
}

class _FakeExpenseRepository implements ExpenseRepository {
  _CapturedExpense? lastExpense;
  final List<ExpenseEntry> expenses = [];

  @override
  Stream<List<ExpenseEntry>> watchExpenses() async* {
    yield List.unmodifiable(expenses);
  }

  @override
  Future<void> createExpense({
    required Cause project,
    required int amountCents,
    required DateTime expenseDate,
    required String vendor,
    required String description,
  }) async {
    lastExpense = _CapturedExpense(
      project: project,
      amountCents: amountCents,
      expenseDate: expenseDate,
      vendor: vendor,
      description: description,
    );
  }
}

class _CapturedExpense {
  const _CapturedExpense({
    required this.project,
    required this.amountCents,
    required this.expenseDate,
    required this.vendor,
    required this.description,
  });

  final Cause project;
  final int amountCents;
  final DateTime expenseDate;
  final String vendor;
  final String description;
}

class _CapturedPledge {
  const _CapturedPledge({
    required this.donorName,
    required this.amountCents,
    required this.donationDate,
    required this.project,
  });

  final String donorName;
  final int amountCents;
  final DateTime donationDate;
  final Cause project;
}
