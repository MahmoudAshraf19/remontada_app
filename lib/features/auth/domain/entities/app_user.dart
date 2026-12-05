/// Authenticated Remontada user entity synchronized with Firebase Auth & Firestore `users`.
class AppUser {
  const AppUser({
    required this.uid,
    required this.email,
    required this.fullName,
    this.username = '',
    this.phone = '',
    this.photoUrl,
    this.role = 'player',
    this.status = 'active',
  });

  final String uid;
  final String email;
  final String fullName;
  final String username;
  final String phone;
  final String? photoUrl;
  final String role;
  final String status;

  bool get isOwner => role == 'owner';
}
