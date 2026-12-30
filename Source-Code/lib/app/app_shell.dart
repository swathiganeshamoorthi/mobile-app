import 'package:charitysync/features/auth/domain/auth_repository.dart';
import 'package:charitysync/features/donations/domain/donation_repository.dart';
import 'package:charitysync/features/donations/presentation/donation_history_screen.dart';
import 'package:charitysync/features/expenses/domain/expense_repository.dart';
import 'package:charitysync/features/home/presentation/home_screen.dart';
import 'package:charitysync/features/projects/domain/project_repository.dart';
import 'package:charitysync/features/projects/presentation/projects_screen.dart';
import 'package:charitysync/features/profile/presentation/profile_screen.dart';
import 'package:charitysync/features/saved/presentation/saved_screen.dart';
import 'package:flutter/material.dart';

class AppShell extends StatefulWidget {
  const AppShell({
    required this.authRepository,
    required this.projectRepository,
    required this.donationRepository,
    required this.expenseRepository,
    super.key,
  });

  final AuthRepository authRepository;
  final ProjectRepository projectRepository;
  final DonationRepository donationRepository;
  final ExpenseRepository expenseRepository;

  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> {
  int _selectedTab = 0;
  final Set<String> _savedCauseIds = <String>{};

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: IndexedStack(
          index: _selectedTab,
          children: [
            HomeScreen(
              savedCauseIds: _savedCauseIds,
              onSaveCause: _toggleSavedCause,
              donationRepository: widget.donationRepository,
            ),
            ProjectsScreen(
              projectRepository: widget.projectRepository,
              savedCauseIds: _savedCauseIds,
              onSaveCause: _toggleSavedCause,
              donationRepository: widget.donationRepository,
            ),
            SavedScreen(
              savedCauseIds: _savedCauseIds,
              onSaveCause: _toggleSavedCause,
              donationRepository: widget.donationRepository,
            ),
            DonationHistoryScreen(
              donationRepository: widget.donationRepository,
            ),
            ProfileScreen(
              authRepository: widget.authRepository,
              projectRepository: widget.projectRepository,
              donationRepository: widget.donationRepository,
              expenseRepository: widget.expenseRepository,
              onSignedOut: () {
                Navigator.of(context).pushNamedAndRemoveUntil(
                  '/welcome',
                  (route) => false,
                );
              },
            ),
          ],
        ),
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _selectedTab,
        onDestinationSelected: (index) {
          setState(() => _selectedTab = index);
        },
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home_rounded),
            label: 'Home',
          ),
          NavigationDestination(
            icon: Icon(Icons.explore_outlined),
            selectedIcon: Icon(Icons.volunteer_activism_rounded),
            label: 'Projects',
          ),
          NavigationDestination(
            icon: Icon(Icons.bookmark_border_rounded),
            selectedIcon: Icon(Icons.bookmark_rounded),
            label: 'Saved',
          ),
          NavigationDestination(
            icon: Icon(Icons.receipt_long_outlined),
            selectedIcon: Icon(Icons.receipt_long_rounded),
            label: 'History',
          ),
          NavigationDestination(
            icon: Icon(Icons.person_outline_rounded),
            selectedIcon: Icon(Icons.person_rounded),
            label: 'Profile',
          ),
        ],
      ),
    );
  }

  void _toggleSavedCause(String causeId) {
    setState(() {
      if (!_savedCauseIds.add(causeId)) {
        _savedCauseIds.remove(causeId);
      }
    });
  }
}
