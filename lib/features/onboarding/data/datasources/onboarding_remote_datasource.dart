import 'package:cloud_firestore/cloud_firestore.dart';

import '../../domain/entities/onboarding_config.dart';

/// Fetches the atomic published onboarding snapshot from Firestore.
abstract interface class OnboardingRemoteDataSource {
  Future<OnboardingConfig?> fetchPublishedConfig();
}

class FirestoreOnboardingRemoteDataSource
    implements OnboardingRemoteDataSource {
  FirestoreOnboardingRemoteDataSource([FirebaseFirestore? firestore])
      : _firestore = firestore;

  final FirebaseFirestore? _firestore;

  @override
  Future<OnboardingConfig?> fetchPublishedConfig() async {
    final db = _firestore ?? FirebaseFirestore.instance;
    final snap = await db
        .collection('onboarding_configs')
        .doc('main')
        .get()
        .timeout(const Duration(seconds: 4));

    if (!snap.exists || snap.data() == null) return null;
    return OnboardingConfig.fromJson(snap.data()!);
  }
}
