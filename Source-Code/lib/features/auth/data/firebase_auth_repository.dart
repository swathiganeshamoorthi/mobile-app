import 'package:charitysync/features/auth/domain/auth_repository.dart';
import 'package:charitysync/features/auth/domain/user_profile.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';

class FirebaseAuthRepository implements AuthRepository {
  FirebaseAuthRepository({
    FirebaseAuth? auth,
    FirebaseFirestore? firestore,
  })  : _auth = auth ?? FirebaseAuth.instance,
        _firestore = firestore ?? FirebaseFirestore.instance;

  final FirebaseAuth _auth;
  final FirebaseFirestore _firestore;

  @override
  bool get hasCurrentUser => _auth.currentUser != null;

  @override
  Future<bool> isCurrentUserAdmin() async {
    final user = _auth.currentUser;
    if (user == null) return false;
    final token = await user.getIdTokenResult(true);
    return token.claims?['admin'] == true;
  }

  @override
  Future<UserProfile> getCurrentUserProfile() async {
    final user = _auth.currentUser;
    if (user == null) {
      throw FirebaseAuthException(
        code: 'user-not-found',
        message: 'There is no signed-in Firebase user.',
      );
    }

    final profileSnapshot =
        await _firestore.collection('users').doc(user.uid).get();
    final profileData = profileSnapshot.data();
    final storedName = profileData?['displayName'];
    final storedEmail = profileData?['email'];
    final storedPhone = profileData?['phoneNumber'];
    final email = user.email ?? (storedEmail is String ? storedEmail : '');
    final authName = user.displayName ?? '';
    final displayName = storedName is String && storedName.trim().isNotEmpty
        ? storedName.trim()
        : authName.trim().isNotEmpty
            ? authName.trim()
            : email.split('@').first;

    return UserProfile(
      displayName: displayName,
      email: email,
      phoneNumber: storedPhone is String ? storedPhone : '',
    );
  }

  @override
  Future<void> signIn({
    required String email,
    required String password,
  }) async {
    await _auth.signInWithEmailAndPassword(
      email: email.trim(),
      password: password,
    );
  }

  @override
  Future<void> register({
    required String name,
    required String email,
    required String phoneNumber,
    required String password,
  }) async {
    final credential = await _auth.createUserWithEmailAndPassword(
      email: email.trim(),
      password: password,
    );
    final user = credential.user;
    if (user == null) {
      throw FirebaseAuthException(
        code: 'missing-user',
        message: 'Firebase did not return the newly created user.',
      );
    }

    try {
      await user.updateDisplayName(name.trim());
      await _firestore.collection('users').doc(user.uid).set({
        'uid': user.uid,
        'displayName': name.trim(),
        'email': email.trim(),
        'phoneNumber': phoneNumber.trim(),
        'createdAt': FieldValue.serverTimestamp(),
      });
    } on FirebaseException catch (profileError) {
      try {
        await user.delete();
      } on FirebaseException catch (rollbackError) {
        throw RegistrationProfileException(
          profileError: profileError,
          rollbackError: rollbackError,
        );
      }
      throw RegistrationProfileException(profileError: profileError);
    }
  }

  @override
  Future<void> signOut() => _auth.signOut();
}

class RegistrationProfileException implements Exception {
  const RegistrationProfileException({
    required this.profileError,
    this.rollbackError,
  });

  final FirebaseException profileError;
  final FirebaseException? rollbackError;
}
