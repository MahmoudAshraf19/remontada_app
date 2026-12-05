import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../app/app_providers.dart';
import '../../data/datasources/firebase_auth_datasource.dart';
import '../../data/repositories/auth_repository_impl.dart';
import '../../domain/entities/app_user.dart';
import '../../domain/repositories/auth_repository.dart';

final authDataSourceProvider = Provider<FirebaseAuthDataSource>((ref) {
  return FirebaseAuthDataSource();
});

final authRepositoryProvider = Provider<AuthRepository>((ref) {
  return AuthRepositoryImpl(ref.watch(authDataSourceProvider));
});

/// Reactive Firebase Auth + Firestore user stream.
final authStateStreamProvider = StreamProvider<AppUser?>((ref) {
  final repo = ref.watch(authRepositoryProvider);
  return repo.authStateChanges().map((user) {
    ref.read(isAuthenticatedProvider.notifier).state = user != null;
    return user;
  });
});

class AuthUiState {
  const AuthUiState({
    this.isLoading = false,
    this.isGoogleLoading = false,
    this.errorMessage,
    this.user,
  });

  final bool isLoading;
  final bool isGoogleLoading;
  final String? errorMessage;
  final AppUser? user;

  AuthUiState copyWith({
    bool? isLoading,
    bool? isGoogleLoading,
    String? errorMessage,
    bool clearError = false,
    AppUser? user,
  }) {
    return AuthUiState(
      isLoading: isLoading ?? this.isLoading,
      isGoogleLoading: isGoogleLoading ?? this.isGoogleLoading,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
      user: user ?? this.user,
    );
  }
}

class AuthController extends StateNotifier<AuthUiState> {
  AuthController(this._repo, this._ref) : super(const AuthUiState());

  final AuthRepository _repo;
  final Ref _ref;

  Future<bool> signInWithEmail({
    required String email,
    required String password,
  }) async {
    state = state.copyWith(isLoading: true, clearError: true);
    try {
      final user = await _repo.signInWithEmail(email: email, password: password);
      _ref.read(isAuthenticatedProvider.notifier).state = true;
      state = state.copyWith(isLoading: false, user: user);
      return true;
    } catch (e) {
      state = state.copyWith(isLoading: false, errorMessage: e.toString());
      return false;
    }
  }

  Future<bool> registerWithEmail({
    required String fullName,
    required String email,
    required String password,
    required String phone,
    required String role,
  }) async {
    state = state.copyWith(isLoading: true, clearError: true);
    try {
      final user = await _repo.registerWithEmail(
        fullName: fullName,
        email: email,
        password: password,
        phone: phone,
        role: role,
      );
      _ref.read(isAuthenticatedProvider.notifier).state = true;
      state = state.copyWith(isLoading: false, user: user);
      return true;
    } catch (e) {
      state = state.copyWith(isLoading: false, errorMessage: e.toString());
      return false;
    }
  }

  Future<bool> signInWithGoogle() async {
    state = state.copyWith(isGoogleLoading: true, clearError: true);
    try {
      final user = await _repo.signInWithGoogle();
      _ref.read(isAuthenticatedProvider.notifier).state = true;
      state = state.copyWith(isGoogleLoading: false, user: user);
      return true;
    } catch (e) {
      state = state.copyWith(isGoogleLoading: false, errorMessage: e.toString());
      return false;
    }
  }

  Future<bool> sendPasswordReset(String email) async {
    state = state.copyWith(isLoading: true, clearError: true);
    try {
      await _repo.sendPasswordResetEmail(email);
      state = state.copyWith(isLoading: false);
      return true;
    } catch (e) {
      state = state.copyWith(isLoading: false, errorMessage: e.toString());
      return false;
    }
  }

  Future<void> signOut() async {
    await _repo.signOut();
    _ref.read(isAuthenticatedProvider.notifier).state = false;
    state = const AuthUiState();
  }

  void clearError() {
    if (state.errorMessage != null) {
      state = state.copyWith(clearError: true);
    }
  }
}

final authControllerProvider =
    StateNotifierProvider<AuthController, AuthUiState>((ref) {
  return AuthController(ref.watch(authRepositoryProvider), ref);
});
