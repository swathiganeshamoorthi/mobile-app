import 'package:charitysync/app/theme/app_theme.dart';
import 'package:charitysync/core/utils/format_amount.dart';
import 'package:charitysync/features/auth/domain/auth_repository.dart';
import 'package:charitysync/features/donations/domain/donation_pledge.dart';
import 'package:charitysync/features/donations/domain/donation_repository.dart';
import 'package:charitysync/features/expenses/domain/expense_entry.dart';
import 'package:charitysync/features/expenses/domain/expense_repository.dart';
import 'package:flutter/material.dart';

class ProjectSummaryScreen extends StatefulWidget {
  const ProjectSummaryScreen({
    required this.authRepository,
    required this.donationRepository,
    required this.expenseRepository,
    super.key,
  });

  final AuthRepository authRepository;
  final DonationRepository donationRepository;
  final ExpenseRepository expenseRepository;

  @override
  State<ProjectSummaryScreen> createState() => _ProjectSummaryScreenState();
}

class _ProjectSummaryScreenState extends State<ProjectSummaryScreen> {
  late Future<bool> _adminCheck;
  late Stream<List<DonationPledge>> _pledgesStream;
  late Stream<List<ExpenseEntry>> _expensesStream;

  @override
  void initState() {
    super.initState();
    _adminCheck = widget.authRepository.isCurrentUserAdmin();
    _pledgesStream = widget.donationRepository.watchPledgesForAdmin();
    _expensesStream = widget.expenseRepository.watchExpenses();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Project summary'),
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.white,
      ),
      body: FutureBuilder<bool>(
        future: _adminCheck,
        builder: (context, adminSnapshot) {
          if (adminSnapshot.connectionState == ConnectionState.waiting) {
            return const Center(
              child: CircularProgressIndicator(color: AppTheme.primary),
            );
          }
          if (adminSnapshot.hasError) {
            return _SummaryMessage(
              icon: Icons.cloud_off_rounded,
              title: 'Could not verify administrator access',
              message: 'Check your connection and try again.',
              actionLabel: 'Try again',
              onAction: _retryAdminCheck,
            );
          }
          if (adminSnapshot.data != true) {
            return const _SummaryMessage(
              icon: Icons.admin_panel_settings_outlined,
              title: 'Administrator access required',
              message: 'Only administrators can view project financial totals.',
            );
          }

          return _buildSummary();
        },
      ),
    );
  }

  Widget _buildSummary() {
    return StreamBuilder<List<DonationPledge>>(
      stream: _pledgesStream,
      builder: (context, pledgesSnapshot) {
        if (pledgesSnapshot.hasError) {
          return _SummaryMessage(
            icon: Icons.cloud_off_rounded,
            title: 'Could not load donation pledges',
            message: 'Check your connection and try again.',
            actionLabel: 'Try again',
            onAction: _retryPledges,
          );
        }
        if (pledgesSnapshot.connectionState == ConnectionState.waiting) {
          return const Center(
            child: CircularProgressIndicator(color: AppTheme.primary),
          );
        }

        return StreamBuilder<List<ExpenseEntry>>(
          stream: _expensesStream,
          builder: (context, expensesSnapshot) {
            if (expensesSnapshot.hasError) {
              return _SummaryMessage(
                icon: Icons.cloud_off_rounded,
                title: 'Could not load project expenses',
                message: 'Check your connection and try again.',
                actionLabel: 'Try again',
                onAction: _retryExpenses,
              );
            }
            if (expensesSnapshot.connectionState == ConnectionState.waiting) {
              return const Center(
                child: CircularProgressIndicator(color: AppTheme.primary),
              );
            }

            final pledges =
                pledgesSnapshot.data ?? const <DonationPledge>[];
            final expenses =
                expensesSnapshot.data ?? const <ExpenseEntry>[];
            final summaries = _summarizeProjects(pledges, expenses);
            final totalPledged = pledges.fold<int>(
              0,
              (total, pledge) => total + pledge.amountCents,
            );
            final totalExpenses = expenses.fold<int>(
              0,
              (total, expense) => total + expense.amountCents,
            );

            return LayoutBuilder(
              builder: (context, constraints) {
                final contentWidth =
                    constraints.maxWidth.clamp(0.0, 760.0).toDouble();

                return Center(
                  child: SizedBox(
                    width: contentWidth,
                    child: ListView(
                      padding: const EdgeInsets.fromLTRB(22, 18, 22, 32),
                      children: [
                        const Text(
                          'Combined project totals',
                          style: TextStyle(
                            color: AppTheme.mutedInk,
                            fontSize: 13,
                          ),
                        ),
                        const SizedBox(height: 13),
                        LayoutBuilder(
                          builder: (context, cardConstraints) {
                            final cards = [
                              _TotalCard(
                                label: 'Total pledged',
                                amountCents: totalPledged,
                                icon: Icons.volunteer_activism_rounded,
                                color: AppTheme.primary,
                              ),
                              _TotalCard(
                                label: 'Total expenses',
                                amountCents: totalExpenses,
                                icon: Icons.receipt_long_rounded,
                                color: const Color(0xFFB66030),
                              ),
                            ];

                            if (cardConstraints.maxWidth < 420) {
                              return Column(
                                children: [
                                  cards[0],
                                  const SizedBox(height: 10),
                                  cards[1],
                                ],
                              );
                            }
                            return Row(
                              children: [
                                Expanded(child: cards[0]),
                                const SizedBox(width: 12),
                                Expanded(child: cards[1]),
                              ],
                            );
                          },
                        ),
                        const SizedBox(height: 13),
                        const Text(
                          'Pledges are saved intentions; no payments have been processed.',
                          style: TextStyle(
                            color: AppTheme.mutedInk,
                            fontSize: 12,
                            height: 1.4,
                          ),
                        ),
                        const SizedBox(height: 24),
                        const Text(
                          'By project',
                          style: TextStyle(
                            color: AppTheme.ink,
                            fontSize: 18,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        const SizedBox(height: 12),
                        if (summaries.isEmpty)
                          const _SummaryMessage(
                            icon: Icons.analytics_outlined,
                            title: 'No project activity yet',
                            message:
                                'Project pledges and expenses will appear here.',
                          )
                        else
                          ...summaries.map(
                            (summary) => Padding(
                              padding: const EdgeInsets.only(bottom: 12),
                              child: _ProjectSummaryCard(summary: summary),
                            ),
                          ),
                      ],
                    ),
                  ),
                );
              },
            );
          },
        );
      },
    );
  }

  void _retryAdminCheck() {
    setState(() {
      _adminCheck = widget.authRepository.isCurrentUserAdmin();
    });
  }

  void _retryPledges() {
    setState(() {
      _pledgesStream = widget.donationRepository.watchPledgesForAdmin();
    });
  }

  void _retryExpenses() {
    setState(() {
      _expensesStream = widget.expenseRepository.watchExpenses();
    });
  }
}

class _ProjectTotals {
  _ProjectTotals({
    required this.projectTitle,
  });

  final String projectTitle;
  int pledgedCents = 0;
  int expenseCents = 0;
}

List<_ProjectTotals> _summarizeProjects(
  List<DonationPledge> pledges,
  List<ExpenseEntry> expenses,
) {
  final summaries = <String, _ProjectTotals>{};

  for (final pledge in pledges) {
    final summary = summaries.putIfAbsent(
      pledge.projectId,
      () => _ProjectTotals(
        projectTitle: pledge.projectTitle,
      ),
    );
    summary.pledgedCents += pledge.amountCents;
  }

  for (final expense in expenses) {
    final summary = summaries.putIfAbsent(
      expense.projectId,
      () => _ProjectTotals(
        projectTitle: expense.projectTitle,
      ),
    );
    summary.expenseCents += expense.amountCents;
  }

  return summaries.values.toList()
    ..sort((first, second) => first.projectTitle.compareTo(second.projectTitle));
}

class _TotalCard extends StatelessWidget {
  const _TotalCard({
    required this.label,
    required this.amountCents,
    required this.icon,
    required this.color,
  });

  final String label;
  final int amountCents;
  final IconData icon;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0xFFE5EAF2)),
      ),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: color.withAlpha(25),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: color, size: 20),
          ),
          const SizedBox(width: 11),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: const TextStyle(
                    color: AppTheme.mutedInk,
                    fontSize: 12,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  _formatCurrency(amountCents),
                  style: const TextStyle(
                    color: AppTheme.ink,
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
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

class _ProjectSummaryCard extends StatelessWidget {
  const _ProjectSummaryCard({required this.summary});

  final _ProjectTotals summary;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0xFFE5EAF2)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            summary.projectTitle,
            style: const TextStyle(
              color: AppTheme.ink,
              fontSize: 15,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                child: _ProjectAmount(
                  label: 'Pledged',
                  amountCents: summary.pledgedCents,
                  color: AppTheme.primary,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _ProjectAmount(
                  label: 'Expenses',
                  amountCents: summary.expenseCents,
                  color: const Color(0xFFB66030),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _ProjectAmount extends StatelessWidget {
  const _ProjectAmount({
    required this.label,
    required this.amountCents,
    required this.color,
  });

  final String label;
  final int amountCents;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            color: AppTheme.mutedInk,
            fontSize: 11,
          ),
        ),
        const SizedBox(height: 3),
        Text(
          _formatCurrency(amountCents),
          style: TextStyle(
            color: color,
            fontSize: 14,
            fontWeight: FontWeight.w800,
          ),
        ),
      ],
    );
  }
}

class _SummaryMessage extends StatelessWidget {
  const _SummaryMessage({
    required this.icon,
    required this.title,
    required this.message,
    this.actionLabel,
    this.onAction,
  });

  final IconData icon;
  final String title;
  final String message;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(28),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, color: AppTheme.primary, size: 42),
            const SizedBox(height: 14),
            Text(
              title,
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: AppTheme.ink,
                fontSize: 17,
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 7),
            Text(
              message,
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: AppTheme.mutedInk,
                fontSize: 13,
                height: 1.45,
              ),
            ),
            if (actionLabel != null && onAction != null) ...[
              const SizedBox(height: 12),
              TextButton.icon(
                onPressed: onAction,
                icon: const Icon(Icons.refresh_rounded),
                label: Text(actionLabel!),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

String _formatCurrency(int amountCents) {
  final amount = formatAmount(amountCents ~/ 100);
  final cents = (amountCents % 100).toString().padLeft(2, '0');
  return 'USD $amount.$cents';
}
