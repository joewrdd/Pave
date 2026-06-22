import 'package:flutter_test/flutter_test.dart';

import 'package:pave/utils/error/app_exception.dart';
import 'package:pave/utils/patch_value.dart';
import 'package:pave/utils/validators/validation.dart';

import '../helpers/test_helpers.dart';

/// Smoke tests covering core utilities. Replace / extend with your own.
void main() {
  setUp(() async {
    await setupTestEnvironment();
  });

  tearDown(() async {
    await cleanupTestEnvironment();
  });

  group('Validator', () {
    test('rejects empty email', () {
      expect(Validator.validateEmail(''), isNotNull);
      expect(Validator.validateEmail(null), isNotNull);
    });

    test('rejects malformed email', () {
      expect(Validator.validateEmail('foo'), isNotNull);
      expect(Validator.validateEmail('foo@bar'), isNotNull);
    });

    test('accepts well-formed email', () {
      expect(Validator.validateEmail('user@example.com'), isNull);
    });

    test('phone validator respects min/max digit bounds', () {
      expect(Validator.validatePhoneNumber('123'), isNotNull);
      expect(
        Validator.validatePhoneNumber('1234567890123456789'),
        isNotNull,
      );
      expect(Validator.validatePhoneNumber('1234567890'), isNull);
    });
  });

  group('PatchValue', () {
    test('absent is distinct from present-with-null', () {
      const absent = PatchValue<String?>.absent();
      const presentNull = PatchValue<String?>.value(null);
      expect(absent.isPresent, isFalse);
      expect(presentNull.isPresent, isTrue);
      expect(absent == presentNull, isFalse);
    });

    test('writeIfPresent only writes when present', () {
      final body = <String, dynamic>{};
      const PatchValue<String?>.absent().writeIfPresent(body, 'x');
      expect(body.containsKey('x'), isFalse);
      const PatchValue<String?>.value('hi').writeIfPresent(body, 'x');
      expect(body['x'], equals('hi'));
    });
  });

  group('AppException', () {
    test('RateLimitedException carries retryAfter', () {
      const e = RateLimitedException(retryAfter: Duration(seconds: 30));
      expect(e.retryAfter, const Duration(seconds: 30));
      expect(e.code, 'NET_429');
    });

    test('ValidationException carries fieldErrors', () {
      const e = ValidationException(
        'Validation failed',
        fieldErrors: {'email': 'Invalid'},
      );
      expect(e.fieldErrors, equals({'email': 'Invalid'}));
    });
  });
}
