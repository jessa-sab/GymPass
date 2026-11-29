import 'package:flutter_test/flutter_test.dart';
import 'package:gympass/core/utils/validators.dart';

void main() {
  group('Validators.email', () {
    test('empty email is rejected', () {
      expect(Validators.email(''), 'Email is required');
      expect(Validators.email('   '), 'Email is required');
      expect(Validators.email(null), 'Email is required');
    });
    test('badly formed email is rejected', () {
      expect(Validators.email('jessa'), 'Enter a valid email');
      expect(Validators.email('jessa@gmail'), 'Enter a valid email');
    });
    test('valid email passes', () {
      expect(Validators.email('jessa@gmail.com'), isNull);
      expect(Validators.email(' member.one+gym@dwcl.edu.ph '), isNull);
    });
  });

  group('Validators.password', () {
    test('requires at least 8 characters', () {
      expect(Validators.password(''), 'Password is required');
      expect(Validators.password('1234567'), 'Password must be at least 8 characters');
      expect(Validators.password('12345678'), isNull);
    });
    test('confirm password must match', () {
      expect(Validators.confirmPassword('abc', 'abcdefgh'), 'Passwords do not match');
      expect(Validators.confirmPassword('', 'abcdefgh'), 'Please confirm your password');
      expect(Validators.confirmPassword('abcdefgh', 'abcdefgh'), isNull);
    });
  });

  group('Validators.fullName and capacity', () {
    test('full name rules', () {
      expect(Validators.fullName(''), 'Full name is required');
      expect(Validators.fullName('A'), 'Name is too short');
      expect(Validators.fullName('Jessa Angela Sabueto'), isNull);
    });
    test('capacity must be 1 to 100', () {
      expect(Validators.capacity('abc'), 'Enter a number');
      expect(Validators.capacity('0'), 'Use a number from 1 to 100');
      expect(Validators.capacity('101'), 'Use a number from 1 to 100');
      expect(Validators.capacity('20'), isNull);
    });
  });
}
