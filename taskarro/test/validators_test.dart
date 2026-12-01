import 'package:flutter_test/flutter_test.dart';
import 'package:taskarro/utils/validators.dart';

void main() {
  group('Email validation', () {
    test('accepts normal emails', () {
      for (final email in [
        'test@test.com',
        'ola.alhodar@gmail.com',
        's202283060@kfupm.edu.sa',
        'parent+kids@mail.co',
        '  spaces@around.com  ',
      ]) {
        expect(Validators.isValidEmail(email), isTrue, reason: email);
      }
    });

    test('rejects invalid emails', () {
      for (final email in [
        'a@b', // no domain ending
        '@gmail.com', // no name
        'name@', // no domain
        'name@gmail', // no .com
        'name@@gmail.com', // two @
        'name gmail.com', // no @
        'na me@gmail.com', // space inside
        'name@gmail.c', // ending too short
        'name..x@gmail.com', // two dots
        '.name@gmail.com', // starts with a dot
        'name@gmail..com', // two dots in domain
      ]) {
        expect(Validators.isValidEmail(email), isFalse, reason: email);
      }
    });

    test('gives clear messages for the form', () {
      expect(Validators.email(''), 'Please enter your email');
      expect(
        Validators.email('a@b'),
        'Please enter a valid email, like name@example.com',
      );
      expect(Validators.email('test@test.com'), isNull);
    });
  });
}
