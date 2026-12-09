import 'package:fakahani/core/networking/api_result.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('ApiResult', () {
    test('success exposes data through when/dataOrNull', () {
      const result = ApiSuccess<int>(42);
      expect(result.isSuccess, isTrue);
      expect(result.dataOrNull, 42);
      expect(result.errorOrNull, isNull);
      expect(
        result.when(success: (data) => 'ok $data', failure: (_) => 'err'),
        'ok 42',
      );
    });

    test('failure exposes the error through when/errorOrNull', () {
      const result = ApiFailure<int>(AppError('nope'));
      expect(result.isFailure, isTrue);
      expect(result.dataOrNull, isNull);
      expect(result.errorOrNull?.message, 'nope');
      expect(
        result.when(
          success: (_) => 'ok',
          failure: (error) => 'err ${error.message}',
        ),
        'err nope',
      );
    });
  });

  group('safeCall', () {
    test('wraps a successful call', () async {
      final result = await safeCall(() async => 'done');
      expect(result.dataOrNull, 'done');
    });

    test('converts a thrown object into a safe failure', () async {
      final result = await safeCall<int>(
        () async => throw StateError('boom'),
        fallbackMessage: 'try again',
      );
      expect(result.isFailure, isTrue);
      expect(result.errorOrNull?.message, 'try again');
      expect(result.errorOrNull?.kind, AppErrorKind.unknown);
    });

    test('passes a thrown AppError through with its kind', () async {
      final result = await safeCall<int>(
        () async => throw const AppError(
          'offline',
          kind: AppErrorKind.network,
        ),
      );
      expect(result.errorOrNull?.kind, AppErrorKind.network);
      expect(result.errorOrNull?.message, 'offline');
    });
  });
}
