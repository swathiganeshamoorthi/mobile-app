import 'package:charitysync/features/auth/domain/user_profile.dart';

abstract interface class AuthRepository {
  bool get hasCurrentUser;

  Future<bool> isCurrentUserAdmin();

  Future<UserProfile> getCurrentUserProfile();

  Future<void> signIn({
    required String email,
    required String password,
  });

  Future<void> register({
    required String name,
    required String email,
    required String phoneNumber,
    required String password,
  });

  Future<void> signOut();
}
