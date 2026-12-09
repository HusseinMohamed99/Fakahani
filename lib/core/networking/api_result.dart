import 'package:fakahani/core/helpers/functions/app_logs.dart';

/// Classification for failures that cross the data layer.
enum AppErrorKind { network, server, unknown }

/// A displayable, classified error. Above the data layer errors are
/// values, not thrown exceptions.
class AppError {
  const AppError(this.message, {this.kind = AppErrorKind.unknown});

  final String message;
  final AppErrorKind kind;

  @override
  String toString() => 'AppError($kind, $message)';
}

/// Sealed success/failure union for data-layer calls.
sealed class ApiResult<T> {
  const ApiResult();

  bool get isSuccess => this is ApiSuccess<T>;
  bool get isFailure => this is ApiFailure<T>;

  T? get dataOrNull => switch (this) {
        ApiSuccess<T>(:final data) => data,
        ApiFailure<T>() => null,
      };

  AppError? get errorOrNull => switch (this) {
        ApiSuccess<T>() => null,
        ApiFailure<T>(:final error) => error,
      };

  R when<R>({
    required R Function(T data) success,
    required R Function(AppError error) failure,
  }) {
    return switch (this) {
      ApiSuccess<T>(:final data) => success(data),
      ApiFailure<T>(:final error) => failure(error),
    };
  }
}

final class ApiSuccess<T> extends ApiResult<T> {
  const ApiSuccess(this.data);

  final T data;
}

final class ApiFailure<T> extends ApiResult<T> {
  const ApiFailure(this.error);

  final AppError error;
}

/// Runs [run] and converts any thrown object into an [ApiFailure]
/// instead of letting it escape the data layer. The raw error is
/// logged (without payloads) and the caller gets a safe message.
Future<ApiResult<T>> safeCall<T>(
  Future<T> Function() run, {
  String fallbackMessage = 'Something went wrong. Please try again.',
}) async {
  try {
    return ApiSuccess(await run());
  } on AppError catch (error) {
    return ApiFailure(error);
  } catch (error, stackTrace) {
    AppLogs.errorLog('safeCall failed: $error\n$stackTrace');
    return ApiFailure(AppError(fallbackMessage));
  }
}
