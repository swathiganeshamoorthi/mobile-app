import 'package:charitysync/features/causes/domain/cause.dart';

abstract interface class ExpenseRepository {
  Future<void> createExpense({
    required Cause project,
    required int amountCents,
    required DateTime expenseDate,
    required String vendor,
    required String description,
  });
}
