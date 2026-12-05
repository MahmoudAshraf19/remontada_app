/// Abstraction for push & local notification initialization and token retrieval.
///
/// Concrete Firebase/APNs integration will plug into this contract once
/// platform credentials are configured.
abstract interface class NotificationService {
  Future<void> initialize();
  Future<String?> getDeviceToken();
}

/// Default no-op implementation used until push credentials are provisioned.
class NoOpNotificationService implements NotificationService {
  const NoOpNotificationService();

  @override
  Future<void> initialize() async {}

  @override
  Future<String?> getDeviceToken() async => null;
}
