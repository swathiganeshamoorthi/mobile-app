import 'package:charitysync/features/causes/domain/cause.dart';
import 'package:charitysync/features/expenses/domain/expense_repository.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class FirebaseExpenseRepository implements ExpenseRepository {
  FirebaseExpenseRepository({
    FirebaseFirestore? firestore,
    FirebaseAuth? auth,
  })  : _firestore = firestore ?? FirebaseFirestore.instance,
        _auth = auth ?? FirebaseAuth.instance;

  final FirebaseFirestore _firestore;
  final FirebaseAuth _auth;

  @override
  Future<void> createExpense({
    required Cause project,
    required int amountCents,
    required DateTime expenseDate,
    required String vendor,
    required String description,
  }) async {
    final user = _auth.currentUser;
    if (user == null) {
      throw FirebaseAuthException(
        code: 'user-not-found',
        message: 'Sign in with an administrator account to record expenses.',
      );
    }

    final token = await user.getIdTokenResult(true);
    if (token.claims?['admin'] != true) {
      throw FirebaseAuthException(
        code: 'admin-required',
        message: 'Only administrators can record expenses.',
      );
    }

    await _firestore.collection('expenses').add({
      'projectId': project.id,
      'projectTitle': project.title,
      'amountCents': amountCents,
      'currency': 'USD',
      'expenseDate': Timestamp.fromDate(
        DateTime(expenseDate.year, expenseDate.month, expenseDate.day),
      ),
      'vendor': vendor.trim(),
      'description': description.trim(),
      'createdBy': user.uid,
      'createdAt': FieldValue.serverTimestamp(),
    });
  }
}
