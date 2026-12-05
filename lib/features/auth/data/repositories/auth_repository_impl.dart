import '../../domain/entities/app_user.dart';
import '../../domain/repositories/auth_repository.dart';
import '../datasources/firebase_auth_datasource.dart';

class AuthRepositoryImpl implements AuthRepository {
  AuthRepositoryImpl(this._remote);

  final FirebaseAuthDataSource _remote;

  @override
  Stream<AppUser?> authStateChanges() => _remote.authStateChanges();

  @override
  AppUser? get currentUser => _remote.currentUser;

  @override
  Future<AppUser> signInWithEmail({
    required String email,
    required String password,
  }) {
    return _remote.signInWithEmail(email: email, password: password);
  }

  @override
  Future<AppUser> registerWithEmail({
    required String fullName,
    required String email,
    required String password,
    required String phone,
    required String role,
  }) {
    return _remote.registerWithEmail(
      fullName: fullName,
      email: email,
      password: password,
      phone: phone,
      role: role,
    );
  }

  @override
  Future<AppUser> signInWithGoogle() => _remote.signInWithGoogle();

  @override
  Future<void> sendPasswordResetEmail(String email) =>
      _remote.sendPasswordResetEmail(email);

  @override
  Future<void> signOut() => _remote.signOut();
}
