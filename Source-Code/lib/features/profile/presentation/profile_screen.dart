import 'package:charitysync/app/theme/app_theme.dart';
import 'package:charitysync/features/auth/domain/auth_repository.dart';
import 'package:charitysync/features/auth/domain/user_profile.dart';
import 'package:charitysync/features/auth/presentation/auth_error_message.dart';
import 'package:charitysync/features/donations/domain/donation_repository.dart';
import 'package:charitysync/features/expenses/domain/expense_repository.dart';
import 'package:charitysync/features/expenses/presentation/admin_expense_create_screen.dart';
import 'package:charitysync/features/expenses/presentation/expense_history_screen.dart';
import 'package:charitysync/features/projects/domain/project_repository.dart';
import 'package:charitysync/features/projects/presentation/admin_project_create_screen.dart';
import 'package:charitysync/features/projects/presentation/project_summary_screen.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({
    required this.authRepository,
    required this.projectRepository,
    required this.donationRepository,
    required this.expenseRepository,
    required this.onSignedOut,
    super.key,
  });

  final AuthRepository authRepository;
  final ProjectRepository projectRepository;
  final DonationRepository donationRepository;
  final ExpenseRepository expenseRepository;
  final VoidCallback onSignedOut;

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  late Future<UserProfile> _profileFuture;
  late Future<bool> _adminFuture;
  bool _isSigningOut = false;
  String? _signOutError;

  @override
  void initState() {
    super.initState();
    _profileFuture = widget.authRepository.getCurrentUserProfile();
    _adminFuture = widget.authRepository.isCurrentUserAdmin();
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final contentWidth =
            constraints.maxWidth.clamp(0.0, 760.0).toDouble();

        return Center(
          child: SizedBox(
            width: contentWidth,
            child: CustomScrollView(
              slivers: [
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(22, 24, 22, 32),
                  sliver: SliverList(
                    delegate: SliverChildListDelegate([
                      Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text(
                                  'YOUR ACCOUNT',
                                  style: TextStyle(
                                    color: AppTheme.mutedInk,
                                    fontSize: 11,
                                    letterSpacing: 1.3,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                                const SizedBox(height: 5),
                                Text(
                                  'Your profile',
                                  style: Theme.of(context)
                                      .textTheme
                                      .headlineSmall
                                      ?.copyWith(
                                        color: AppTheme.ink,
                                        fontWeight: FontWeight.w800,
                                      ),
                                ),
                              ],
                            ),
                          ),
                          IconButton(
                            tooltip: 'Refresh profile',
                            onPressed: _reloadProfile,
                            icon: const Icon(Icons.refresh_rounded),
                            color: AppTheme.primary,
                          ),
                        ],
                      ),
                      const SizedBox(height: 22),
                      FutureBuilder<UserProfile>(
                        future: _profileFuture,
                        builder: (context, snapshot) {
                          if (snapshot.connectionState ==
                              ConnectionState.waiting) {
                            return const _ProfileLoading();
                          }
                          if (snapshot.hasError || !snapshot.hasData) {
                            return _ProfileLoadError(
                              onRetry: _reloadProfile,
                            );
                          }

                          return _profileContent(snapshot.data!);
                        },
                      ),
                    ]),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _profileContent(UserProfile profile) {
    final displayName = profile.displayName.trim().isEmpty
        ? 'CharitySync member'
        : profile.displayName.trim();
    final nameParts = displayName.split(RegExp(r'\s+'));
    final initials = nameParts
        .take(2)
        .map((part) => part.substring(0, 1).toUpperCase())
        .join();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Container(
          padding: const EdgeInsets.all(22),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [Color(0xFF3478E5), AppTheme.navy],
            ),
            borderRadius: BorderRadius.circular(24),
            boxShadow: const [
              BoxShadow(
                color: Color(0x20174EA6),
                blurRadius: 22,
                offset: Offset(0, 10),
              ),
            ],
          ),
          child: Row(
            children: [
              Container(
                width: 68,
                height: 68,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: Colors.white.withAlpha(35),
                  shape: BoxShape.circle,
                  border: Border.all(color: Colors.white.withAlpha(95)),
                ),
                child: Text(
                  initials,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 23,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      displayName,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 20,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 5),
                    Text(
                      profile.email,
                      style: TextStyle(
                        color: Colors.white.withAlpha(225),
                        fontSize: 13,
                      ),
                    ),
                  ],
                ),
              ),
              const Icon(
                Icons.verified_user_rounded,
                color: Color(0xFFD8E7FF),
                size: 23,
              ),
            ],
          ),
        ),
        const SizedBox(height: 25),
        const Text(
          'Personal information',
          style: TextStyle(
            color: AppTheme.ink,
            fontSize: 18,
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: 12),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 17),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: const Color(0xFFE5EAF2)),
          ),
          child: Column(
            children: [
              _ProfileInfoRow(
                icon: Icons.person_outline_rounded,
                label: 'Full name',
                value: displayName,
              ),
              const Divider(height: 1, color: Color(0xFFEDF0F5)),
              _ProfileInfoRow(
                icon: Icons.mail_outline_rounded,
                label: 'Email address',
                value: profile.email,
              ),
              const Divider(height: 1, color: Color(0xFFEDF0F5)),
              _ProfileInfoRow(
                icon: Icons.phone_outlined,
                label: 'Phone number',
                value: profile.phoneNumber.isEmpty
                    ? 'Not added yet'
                    : profile.phoneNumber,
              ),
            ],
          ),
        ),
        const SizedBox(height: 18),
        _adminTools(),
        if (_signOutError != null) ...[
          const SizedBox(height: 18),
          _ProfileErrorBanner(message: _signOutError!),
        ],
        const SizedBox(height: 28),
        OutlinedButton.icon(
          key: const ValueKey('profile-logout'),
          onPressed: _isSigningOut ? null : _confirmSignOut,
          icon: _isSigningOut
              ? const SizedBox(
                  width: 18,
                  height: 18,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : const Icon(Icons.logout_rounded),
          label: Text(_isSigningOut ? 'Signing out...' : 'Log out'),
          style: OutlinedButton.styleFrom(
            foregroundColor: const Color(0xFFB63F43),
            backgroundColor: Colors.white,
            minimumSize: const Size.fromHeight(52),
            side: const BorderSide(color: Color(0xFFF0D7D8)),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
            textStyle: const TextStyle(fontWeight: FontWeight.w700),
          ),
        ),
      ],
    );
  }

  Widget _adminTools() {
    return FutureBuilder<bool>(
      future: _adminFuture,
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return const _AdminStatusNotice(
            message: 'Administrator access could not be verified.',
          );
        }
        if (snapshot.data != true) return const SizedBox.shrink();

        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Container(
              padding: const EdgeInsets.all(17),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: const Color(0xFFDCE7F8)),
              ),
              child: Row(
                children: [
                  Container(
                    width: 42,
                    height: 42,
                    decoration: BoxDecoration(
                      color: AppTheme.paleBlue,
                      borderRadius: BorderRadius.circular(13),
                    ),
                    child: const Icon(
                      Icons.admin_panel_settings_rounded,
                      color: AppTheme.primary,
                    ),
                  ),
                  const SizedBox(width: 12),
                  const Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Administration',
                          style: TextStyle(
                            color: AppTheme.ink,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        SizedBox(height: 4),
                        Text(
                          'Manage projects and expenses',
                          style: TextStyle(
                            color: AppTheme.mutedInk,
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    key: const ValueKey('admin-projects-open'),
                    tooltip: 'Create a project',
                    onPressed: () {
                      Navigator.of(context).push(
                        MaterialPageRoute<void>(
                          builder: (_) => AdminProjectCreateScreen(
                            authRepository: widget.authRepository,
                            projectRepository: widget.projectRepository,
                          ),
                        ),
                      );
                    },
                    icon: const Icon(Icons.arrow_forward_rounded),
                    color: AppTheme.primary,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 10),
            OutlinedButton.icon(
              key: const ValueKey('admin-expenses-open'),
              onPressed: () {
                Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => AdminExpenseCreateScreen(
                      authRepository: widget.authRepository,
                      projectRepository: widget.projectRepository,
                      expenseRepository: widget.expenseRepository,
                    ),
                  ),
                );
              },
              icon: const Icon(Icons.receipt_long_outlined),
              label: const Text('Record an expense'),
              style: OutlinedButton.styleFrom(
                foregroundColor: AppTheme.primary,
                backgroundColor: Colors.white,
                minimumSize: const Size.fromHeight(48),
                side: const BorderSide(color: Color(0xFFDCE7F8)),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(15),
                ),
                textStyle: const TextStyle(fontWeight: FontWeight.w700),
              ),
            ),
            const SizedBox(height: 8),
            OutlinedButton.icon(
              key: const ValueKey('admin-expense-history-open'),
              onPressed: () {
                Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => ExpenseHistoryScreen(
                      authRepository: widget.authRepository,
                      expenseRepository: widget.expenseRepository,
                    ),
                  ),
                );
              },
              icon: const Icon(Icons.history_rounded),
              label: const Text('View expense history'),
              style: OutlinedButton.styleFrom(
                foregroundColor: AppTheme.primary,
                backgroundColor: Colors.white,
                minimumSize: const Size.fromHeight(48),
                side: const BorderSide(color: Color(0xFFDCE7F8)),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(15),
                ),
                textStyle: const TextStyle(fontWeight: FontWeight.w700),
              ),
            ),
            const SizedBox(height: 8),
            OutlinedButton.icon(
              key: const ValueKey('admin-project-summary-open'),
              onPressed: () {
                Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => ProjectSummaryScreen(
                      authRepository: widget.authRepository,
                      donationRepository: widget.donationRepository,
                      expenseRepository: widget.expenseRepository,
                    ),
                  ),
                );
              },
              icon: const Icon(Icons.analytics_outlined),
              label: const Text('View project summary'),
              style: OutlinedButton.styleFrom(
                foregroundColor: AppTheme.primary,
                backgroundColor: Colors.white,
                minimumSize: const Size.fromHeight(48),
                side: const BorderSide(color: Color(0xFFDCE7F8)),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(15),
                ),
                textStyle: const TextStyle(fontWeight: FontWeight.w700),
              ),
            ),
          ],
        );
      },
    );
  }

  Future<void> _confirmSignOut() async {
    final shouldSignOut = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        icon: const Icon(
          Icons.logout_rounded,
          color: AppTheme.primary,
        ),
        title: const Text('Log out of CharitySync?'),
        content: const Text(
          'You can sign back in any time to continue supporting causes.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            key: const ValueKey('profile-confirm-logout'),
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Log out'),
          ),
        ],
      ),
    );

    if (shouldSignOut != true || !mounted) return;

    setState(() {
      _isSigningOut = true;
      _signOutError = null;
    });

    try {
      await widget.authRepository.signOut();
      if (!mounted) return;
      widget.onSignedOut();
    } on FirebaseAuthException catch (error) {
      if (mounted) {
        setState(() => _signOutError = authErrorMessage(error));
      }
    } on FirebaseException {
      if (mounted) {
        setState(
          () => _signOutError = 'Could not log out. Please try again.',
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isSigningOut = false);
      }
    }
  }

  void _reloadProfile() {
    setState(() {
      _signOutError = null;
      _profileFuture = widget.authRepository.getCurrentUserProfile();
      _adminFuture = widget.authRepository.isCurrentUserAdmin();
    });
  }
}

class _ProfileInfoRow extends StatelessWidget {
  const _ProfileInfoRow({
    required this.icon,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 15),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: AppTheme.paleBlue,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: AppTheme.primary, size: 20),
          ),
          const SizedBox(width: 13),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: const TextStyle(
                    color: AppTheme.mutedInk,
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  value,
                  style: const TextStyle(
                    color: AppTheme.ink,
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ProfileLoading extends StatelessWidget {
  const _ProfileLoading();

  @override
  Widget build(BuildContext context) {
    return const Padding(
      padding: EdgeInsets.symmetric(vertical: 80),
      child: Center(
        child: CircularProgressIndicator(color: AppTheme.primary),
      ),
    );
  }
}

class _ProfileLoadError extends StatelessWidget {
  const _ProfileLoadError({required this.onRetry});

  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0xFFE5EAF2)),
      ),
      child: Column(
        children: [
          const Icon(
            Icons.cloud_off_rounded,
            color: AppTheme.mutedInk,
            size: 34,
          ),
          const SizedBox(height: 12),
          const Text(
            'Could not load your profile',
            style: TextStyle(
              color: AppTheme.ink,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 5),
          const Text(
            'Check your connection and try again.',
            textAlign: TextAlign.center,
            style: TextStyle(color: AppTheme.mutedInk),
          ),
          const SizedBox(height: 14),
          TextButton.icon(
            onPressed: onRetry,
            icon: const Icon(Icons.refresh_rounded),
            label: const Text('Try again'),
          ),
        ],
      ),
    );
  }
}

class _ProfileErrorBanner extends StatelessWidget {
  const _ProfileErrorBanner({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(13),
      decoration: BoxDecoration(
        color: const Color(0xFFFFEEEE),
        borderRadius: BorderRadius.circular(13),
        border: Border.all(color: const Color(0xFFF3C9C6)),
      ),
      child: Text(
        message,
        style: const TextStyle(
          color: Color(0xFF8F302B),
          fontSize: 12,
          height: 1.4,
        ),
      ),
    );
  }

  class _AdminStatusNotice extends StatelessWidget {
    const _AdminStatusNotice({required this.message});

    final String message;

    @override
    Widget build(BuildContext context) {
      return Padding(
        padding: const EdgeInsets.only(top: 18),
        child: Text(
          message,
          style: const TextStyle(
            color: AppTheme.mutedInk,
            fontSize: 12,
          ),
        ),
      );
    }
  }
}
