abstract interface class AuthRepository {
  bool get hasCurrentUser;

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
}
