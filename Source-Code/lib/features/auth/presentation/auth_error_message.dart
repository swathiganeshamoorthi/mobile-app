import 'package:charitysync/features/auth/data/firebase_auth_repository.dart';
import 'package:firebase_auth/firebase_auth.dart';

String authErrorMessage(FirebaseAuthException error) {
  switch (error.code) {
    case 'email-already-in-use':
      return 'An account already exists for this email. Try signing in.';
    case 'invalid-email':
      return 'Enter a valid email address.';
    case 'invalid-credential':
    case 'user-not-found':
    case 'wrong-password':
      return 'The email or password is incorrect.';
    case 'weak-password':
      return 'Choose a stronger password and try again.';
    case 'user-disabled':
      return 'This account has been disabled. Contact support.';
    case 'too-many-requests':
      return 'Too many attempts. Please wait a moment and try again.';
    case 'network-request-failed':
      return 'Could not connect. Check your internet connection and retry.';
    case 'operation-not-allowed':
      return 'Email and password sign-in is not enabled for this Firebase project.';
    default:
      return 'Authentication failed. Please try again.';
  }
}

String registrationProfileErrorMessage(
  RegistrationProfileException error,
) {
  if (error.rollbackError != null) {
    return 'Your account was created, but its profile could not be saved. '
        'Please contact support before trying again.';
  }
  return 'We could not save your profile, so account creation was canceled. '
      'Please try again.';
}
