import 'package:flutter_test/flutter_test.dart';
import 'package:nsera_mobile/core/auth/auth_validators.dart';

void main() {
  group('AuthValidators', () {
    test('emailError exige un format plausible', () {
      expect(AuthValidators.emailError(null), isNotNull);
      expect(AuthValidators.emailError(''), isNotNull);
      expect(AuthValidators.emailError('  '), isNotNull);
      expect(AuthValidators.emailError('pas-un-email'), isNotNull);
      expect(AuthValidators.emailError('a@b.c'), isNull);
      expect(AuthValidators.emailError(' user@example.com '), isNull);
    });

    test('passwordError respecte la longueur minimale', () {
      expect(AuthValidators.passwordError(null), isNotNull);
      expect(AuthValidators.passwordError('short'), isNotNull);
      expect(AuthValidators.passwordError('12345678'), isNull);
    });

    test('confirmPasswordError détecte l’écart', () {
      expect(AuthValidators.confirmPasswordError('abc', ''), isNotNull);
      expect(AuthValidators.confirmPasswordError('abc', 'ab'), isNotNull);
      expect(AuthValidators.confirmPasswordError('abc', 'abc'), isNull);
    });
  });
}
