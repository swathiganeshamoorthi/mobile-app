import 'package:charitysync/features/causes/domain/cause.dart';
import 'package:charitysync/features/expenses/domain/expense_entry.dart';

abstract interface class ExpenseRepository {
  Stream<List<ExpenseEntry>> watchExpenses();

  Future<void> createExpense({
    required Cause project,
    required int amountCents,
    required DateTime expenseDate,
    required String vendor,
    required String description,
  });
}
