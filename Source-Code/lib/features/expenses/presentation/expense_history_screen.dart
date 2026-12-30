import 'package:charitysync/app/theme/app_theme.dart';
import 'package:charitysync/core/utils/format_amount.dart';
import 'package:charitysync/features/auth/domain/auth_repository.dart';
import 'package:charitysync/features/expenses/domain/expense_entry.dart';
import 'package:charitysync/features/expenses/domain/expense_repository.dart';
import 'package:flutter/material.dart';

class ExpenseHistoryScreen extends StatefulWidget {
  const ExpenseHistoryScreen({
    required this.authRepository,
    required this.expenseRepository,
    super.key,
  });

  final AuthRepository authRepository;
  final ExpenseRepository expenseRepository;

  @override
  State<ExpenseHistoryScreen> createState() => _ExpenseHistoryScreenState();
}

class _ExpenseHistoryScreenState extends State<ExpenseHistoryScreen> {
  late Future<bool> _adminCheck;
  late Stream<List<ExpenseEntry>> _expensesStream;

  @override
  void initState() {
    super.initState();
    _adminCheck = widget.authRepository.isCurrentUserAdmin();
    _expensesStream = widget.expenseRepository.watchExpenses();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Expense history'),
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
            return _HistoryMessage(
              icon: Icons.cloud_off_rounded,
              title: 'Could not verify administrator access',
              message: 'Check your connection and try again.',
              actionLabel: 'Try again',
              onAction: _retryAdminCheck,
            );
          }
          if (adminSnapshot.data != true) {
            return const _HistoryMessage(
              icon: Icons.admin_panel_settings_outlined,
              title: 'Administrator access required',
              message: 'Only administrators can view project expenses.',
            );
          }

          return _buildHistory();
        },
      ),
    );
  }

  Widget _buildHistory() {
    return LayoutBuilder(
      builder: (context, constraints) {
        final contentWidth =
            constraints.maxWidth.clamp(0.0, 760.0).toDouble();

        return Center(
          child: SizedBox(
            width: contentWidth,
            child: StreamBuilder<List<ExpenseEntry>>(
              stream: _expensesStream,
              builder: (context, snapshot) {
                if (snapshot.hasError) {
                  return _HistoryMessage(
                    icon: Icons.cloud_off_rounded,
                    title: 'Could not load expenses',
                    message: 'Check your connection and try again.',
                    actionLabel: 'Try again',
                    onAction: _retryExpenses,
                  );
                }
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(
                    child: CircularProgressIndicator(
                      color: AppTheme.primary,
                    ),
                  );
                }

                final expenses = snapshot.data ?? const <ExpenseEntry>[];
                if (expenses.isEmpty) {
                  return const _HistoryMessage(
                    icon: Icons.receipt_long_outlined,
                    title: 'No expenses recorded',
                    message:
                        'Expenses recorded for projects will appear here.',
                  );
                }

                final totalCents = expenses.fold<int>(
                  0,
                  (total, expense) => total + expense.amountCents,
                );

                return ListView(
                  padding: const EdgeInsets.fromLTRB(22, 18, 22, 32),
                  children: [
                    Container(
                      padding: const EdgeInsets.all(19),
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(
                          colors: [Color(0xFF3478E5), AppTheme.navy],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        ),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '${expenses.length} ${expenses.length == 1 ? 'expense' : 'expenses'} recorded',
                            style: TextStyle(
                              color: Colors.white.withAlpha(220),
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'Total expenses ${_formatCurrency('USD', totalCents)}',
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 18,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 22),
                    const Text(
                      'Recent project expenses',
                      style: TextStyle(
                        color: AppTheme.ink,
                        fontSize: 18,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 12),
                    for (final expense in expenses) ...[
                      _ExpenseCard(
                        key: ValueKey(expense.id),
                        expense: expense,
                      ),
                      const SizedBox(height: 12),
                    ],
                  ],
                );
              },
            ),
          ),
        );
      },
    );
  }

  void _retryAdminCheck() {
    setState(() {
      _adminCheck = widget.authRepository.isCurrentUserAdmin();
    });
  }

  void _retryExpenses() {
    setState(() {
      _expensesStream = widget.expenseRepository.watchExpenses();
    });
  }
}

class _ExpenseCard extends StatelessWidget {
  const _ExpenseCard({
    required this.expense,
    super.key,
  });

  final ExpenseEntry expense;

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
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Text(
                  expense.projectTitle,
                  style: const TextStyle(
                    color: AppTheme.ink,
                    fontSize: 15,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Text(
                _formatCurrency(expense.currency, expense.amountCents),
                style: const TextStyle(
                  color: AppTheme.primary,
                  fontSize: 16,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ],
          ),
          const SizedBox(height: 9),
          Text(
            expense.description,
            style: const TextStyle(
              color: AppTheme.ink,
              fontSize: 13,
              height: 1.4,
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              const Icon(
                Icons.storefront_outlined,
                size: 15,
                color: AppTheme.mutedInk,
              ),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  expense.vendor,
                  style: const TextStyle(
                    color: AppTheme.mutedInk,
                    fontSize: 12,
                  ),
                ),
              ),
              const Icon(
                Icons.calendar_today_rounded,
                size: 14,
                color: AppTheme.mutedInk,
              ),
              const SizedBox(width: 6),
              Text(
                MaterialLocalizations.of(context)
                    .formatMediumDate(expense.expenseDate),
                style: const TextStyle(
                  color: AppTheme.mutedInk,
                  fontSize: 12,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _HistoryMessage extends StatelessWidget {
  const _HistoryMessage({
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
            Icon(icon, size: 42, color: AppTheme.primary),
            const SizedBox(height: 14),
            Text(
              title,
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: AppTheme.ink,
                fontSize: 18,
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              message,
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: AppTheme.mutedInk,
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

String _formatCurrency(String currency, int amountCents) {
  final wholeAmount = formatAmount(amountCents ~/ 100);
  final cents = (amountCents % 100).toString().padLeft(2, '0');
  return '$currency $wholeAmount.$cents';
}
