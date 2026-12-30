import 'package:charitysync/features/causes/domain/cause.dart';
import 'package:charitysync/features/projects/domain/project_repository.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

class FirebaseProjectRepository implements ProjectRepository {
  FirebaseProjectRepository({
    FirebaseFirestore? firestore,
    FirebaseAuth? auth,
  })  : _firestore = firestore ?? FirebaseFirestore.instance,
        _auth = auth ?? FirebaseAuth.instance;

  final FirebaseFirestore _firestore;
  final FirebaseAuth _auth;

  @override
  Stream<List<Cause>> watchAvailableProjects() {
    return _firestore
        .collection('projects')
        .where('status', isEqualTo: 'active')
        .snapshots()
        .map((snapshot) {
      final projects = snapshot.docs.map(_causeFromDocument).toList();
      projects.sort((first, second) {
        final firstCreatedAt = first.createdAt;
        final secondCreatedAt = second.createdAt;
        if (firstCreatedAt == null) return secondCreatedAt == null ? 0 : 1;
        if (secondCreatedAt == null) return -1;
        return secondCreatedAt.compareTo(firstCreatedAt);
      });
      return projects.map((project) => project.cause).toList();
    });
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
    final user = _auth.currentUser;
    if (user == null) {
      throw FirebaseAuthException(
        code: 'user-not-found',
        message: 'Sign in with an administrator account to create projects.',
      );
    }

    final token = await user.getIdTokenResult(true);
    if (token.claims?['admin'] != true) {
      throw FirebaseAuthException(
        code: 'admin-required',
        message: 'Only administrators can create donation projects.',
      );
    }

    await _firestore.collection('projects').add({
      'title': title.trim(),
      'organization': organization.trim(),
      'category': category,
      'description': description.trim(),
      'goal': goal,
      'raised': 0,
      'daysLeft': daysLeft,
      'status': 'active',
      'createdBy': user.uid,
      'createdAt': FieldValue.serverTimestamp(),
    });
  }
}

class _StoredProject {
  const _StoredProject({required this.cause, required this.createdAt});

  final Cause cause;
  final DateTime? createdAt;
}

_StoredProject _causeFromDocument(
  QueryDocumentSnapshot<Map<String, dynamic>> document,
) {
  final data = document.data();
  final category = data['category'] as String;
  final createdAtValue = data['createdAt'];
  final createdAt =
      createdAtValue is Timestamp ? createdAtValue.toDate() : null;

  return _StoredProject(
    cause: Cause(
      id: document.id,
      title: data['title'] as String,
      organization: data['organization'] as String,
      category: category,
      raised: data['raised'] as int,
      goal: data['goal'] as int,
      daysLeft: data['daysLeft'] as int,
      icon: _iconForCategory(category),
      color: _colorForCategory(category),
      description: data['description'] as String,
    ),
    createdAt: createdAt,
  );
}

IconData _iconForCategory(String category) {
  return switch (category) {
    'Education' => Icons.menu_book_rounded,
    'Environment' => Icons.yard_rounded,
    'Community' => Icons.soup_kitchen_rounded,
    'Animals' => Icons.pets_rounded,
    _ => Icons.volunteer_activism_rounded,
  };
}

Color _colorForCategory(String category) {
  return switch (category) {
    'Education' => const Color(0xFFFFE6B8),
    'Environment' => const Color(0xFFD8F0D8),
    'Community' => const Color(0xFFFFDFD5),
    'Animals' => const Color(0xFFE6DFFF),
    _ => const Color(0xFFEAF2FF),
  };
}
