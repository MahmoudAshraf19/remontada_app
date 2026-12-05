import '../entities/app_user.dart';

/// Contract for authentication operations across Firebase Auth and Firestore user profiles.
abstract interface class AuthRepository {
  Stream<AppUser?> authStateChanges();

  AppUser? get currentUser;

  Future<AppUser> signInWithEmail({
    required String email,
    required String password,
  });

  Future<AppUser> registerWithEmail({
    required String fullName,
    required String email,
    required String password,
    required String phone,
    required String role,
  });

  Future<AppUser> signInWithGoogle();

  Future<void> sendPasswordResetEmail(String email);

  Future<void> signOut();
}
