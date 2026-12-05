import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';

import '../../domain/entities/app_user.dart';

/// Auth exception with user-friendly message.
class AuthException implements Exception {
  const AuthException(this.message);
  final String message;

  @override
  String toString() => message;
}

class FirebaseAuthDataSource {
  FirebaseAuthDataSource({
    FirebaseAuth? auth,
    FirebaseFirestore? firestore,
  })  : _auth = auth,
        _firestore = firestore;

  final FirebaseAuth? _auth;
  final FirebaseFirestore? _firestore;

  FirebaseAuth get _firebaseAuth => _auth ?? FirebaseAuth.instance;
  FirebaseFirestore get _db => _firestore ?? FirebaseFirestore.instance;

  AppUser _mapFirebaseUser(User user, [Map<String, dynamic>? docData]) {
    final fullNameField = docData?['fullName'];
    String resolvedName = user.displayName ?? '';
    if (fullNameField is Map<String, dynamic>) {
      final en = fullNameField['en'] as String? ?? '';
      final ar = fullNameField['ar'] as String? ?? '';
      if (en.isNotEmpty || ar.isNotEmpty) {
        resolvedName = ar.isNotEmpty ? ar : en;
      }
    } else if (fullNameField is String && fullNameField.isNotEmpty) {
      resolvedName = fullNameField;
    }

    return AppUser(
      uid: user.uid,
      email: user.email ?? (docData?['email'] as String? ?? ''),
      fullName: resolvedName,
      username: (docData?['username'] as String?) ?? '',
      phone: (docData?['phone'] as String?) ?? (user.phoneNumber ?? ''),
      photoUrl: (docData?['avatarUrl'] as String?) ?? user.photoURL,
      role: (docData?['role'] as String?) ?? 'player',
      status: (docData?['status'] as String?) ?? 'active',
    );
  }

  Future<Map<String, dynamic>?> _fetchUserDoc(String uid) async {
    try {
      final snap = await _db
          .collection('users')
          .doc(uid)
          .get()
          .timeout(const Duration(seconds: 4));
      return snap.data();
    } catch (_) {
      return null;
    }
  }

  Future<void> _upsertUserDoc(User user, {
    String? fullName,
    String? phone,
    String? role,
  }) async {
    final docRef = _db.collection('users').doc(user.uid);
    DocumentSnapshot<Map<String, dynamic>>? existing;
    try {
      existing = await docRef.get();
    } catch (_) {
      existing = null;
    }
    final payload = <String, dynamic>{
      'id': user.uid,
      'email': (user.email ?? '').toLowerCase(),
      'avatarUrl': user.photoURL,
      'updatedAt': FieldValue.serverTimestamp(),
    };

    if (fullName != null && fullName.trim().isNotEmpty) {
      payload['fullName'] = {'ar': fullName.trim(), 'en': fullName.trim()};
    } else if (existing == null || !existing.exists) {
      final fallback = user.displayName ?? user.email?.split('@').first ?? 'User';
      payload['fullName'] = {'ar': fallback, 'en': fallback};
    }

    if (phone != null && phone.trim().isNotEmpty) {
      payload['phone'] = phone.trim();
    }

    if (existing == null || !existing.exists) {
      payload['role'] = role ?? 'player';
      payload['status'] = 'active';
      payload['createdAt'] = FieldValue.serverTimestamp();
    }

    await docRef.set(payload, SetOptions(merge: true));
  }

  String _mapAuthError(FirebaseAuthException e) {
    return switch (e.code) {
      'user-not-found' || 'wrong-password' || 'invalid-credential' =>
        'Invalid email or password. Please check your credentials.',
      'invalid-email' => 'Please enter a valid email address.',
      'email-already-in-use' => 'An account already exists with this email.',
      'weak-password' => 'Password must be at least 6 characters.',
      'user-disabled' => 'This account has been suspended.',
      'too-many-requests' => 'Too many attempts. Please try again later.',
      'network-request-failed' => 'Network error. Check your internet connection.',
      'popup-closed-by-user' => 'Sign-in was cancelled before completion.',
      _ => e.message ?? 'Authentication failed. Please try again.',
    };
  }

  Stream<AppUser?> authStateChanges() {
    return _firebaseAuth.authStateChanges().asyncMap((user) async {
      if (user == null) return null;
      final data = await _fetchUserDoc(user.uid);
      return _mapFirebaseUser(user, data);
    });
  }

  AppUser? get currentUser {
    final user = _firebaseAuth.currentUser;
    if (user == null) return null;
    return _mapFirebaseUser(user);
  }

  Future<AppUser> signInWithEmail({
    required String email,
    required String password,
  }) async {
    try {
      final cred = await _firebaseAuth.signInWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );
      final user = cred.user;
      if (user == null) throw const AuthException('Sign-in failed.');
      final data = await _fetchUserDoc(user.uid);
      final mapped = _mapFirebaseUser(user, data);
      if (mapped.status == 'suspended') {
        await _firebaseAuth.signOut();
        throw const AuthException('This account has been suspended.');
      }
      return mapped;
    } on FirebaseAuthException catch (e) {
      throw AuthException(_mapAuthError(e));
    }
  }

  Future<AppUser> registerWithEmail({
    required String fullName,
    required String email,
    required String password,
    required String phone,
    required String role,
  }) async {
    try {
      final cred = await _firebaseAuth.createUserWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );
      final user = cred.user;
      if (user == null) throw const AuthException('Registration failed.');
      await user.updateDisplayName(fullName.trim());
      await _upsertUserDoc(
        user,
        fullName: fullName,
        phone: phone,
        role: role,
      );
      final data = await _fetchUserDoc(user.uid);
      return _mapFirebaseUser(user, data);
    } on FirebaseAuthException catch (e) {
      throw AuthException(_mapAuthError(e));
    }
  }

  Future<AppUser> signInWithGoogle() async {
    try {
      final provider = GoogleAuthProvider();
      final cred = kIsWeb
          ? await _firebaseAuth.signInWithPopup(provider)
          : await _firebaseAuth.signInWithProvider(provider);
      final user = cred.user;
      if (user == null) throw const AuthException('Google sign-in failed.');
      await _upsertUserDoc(user);
      final data = await _fetchUserDoc(user.uid);
      return _mapFirebaseUser(user, data);
    } on FirebaseAuthException catch (e) {
      throw AuthException(_mapAuthError(e));
    }
  }

  Future<void> sendPasswordResetEmail(String email) async {
    try {
      await _firebaseAuth.sendPasswordResetEmail(email: email.trim());
    } on FirebaseAuthException catch (e) {
      throw AuthException(_mapAuthError(e));
    }
  }

  Future<void> signOut() async {
    await _firebaseAuth.signOut();
  }
}
