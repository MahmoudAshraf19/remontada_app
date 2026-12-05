import '../../core/errors/error_handler.dart';
import '../../core/errors/failures.dart';

/// Executes an async operation and maps thrown exceptions into [Failure].
mixin SafeAsyncMixin {
  Future<({T? data, Failure? failure})> guardAsync<T>(
    Future<T> Function() action,
  ) async {
    try {
      final result = await action();
      return (data: result, failure: null);
    } catch (error) {
      return (data: null, failure: ErrorHandler.mapToFailure(error));
    }
  }
}
