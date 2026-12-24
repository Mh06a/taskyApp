import 'package:flutter_test/flutter_test.dart';
import 'package:tasky/core/validators/validators.dart';
import 'package:tasky/core/enums/validation_error.dart';

void main() {
  group('Validators', () {
    test('taskTitle validates empty and too long titles', () {
      expect(Validators.taskTitle(''), ValidationError.titleEmpty);
      expect(Validators.taskTitle('Valid Title'), isNull);
      expect(Validators.taskTitle('a' * 81), ValidationError.titleTooLong);
    });

    test('taskDescription validates max length', () {
      expect(Validators.taskDescription('Valid Desc'), isNull);
      expect(
        Validators.taskDescription('a' * 301),
        ValidationError.descriptionTooLong,
      );
    });

    test('userName validates empty and too long names', () {
      expect(Validators.userName(''), ValidationError.nameEmpty);
      expect(Validators.userName('John Doe'), isNull);
      expect(Validators.userName('a' * 41), ValidationError.nameTooLong);
    });

    test('quote validates max length', () {
      expect(Validators.quote('Valid Quote'), isNull);
      expect(Validators.quote('a' * 121), ValidationError.quoteTooLong);
    });

    test('email validates empty and malformed addresses', () {
      expect(Validators.email(''), ValidationError.emailEmpty);
      expect(Validators.email('abc'), ValidationError.emailInvalid);
      expect(Validators.email('a@b'), ValidationError.emailInvalid);
      expect(Validators.email('a@b.co'), isNull);
    });

    test('newPassword enforces length limits', () {
      expect(Validators.newPassword(''), ValidationError.passwordEmpty);
      expect(
        Validators.newPassword('1234567'),
        ValidationError.passwordTooShort,
      );
      expect(Validators.newPassword('12345678'), isNull);
      expect(Validators.newPassword('a' * 73), ValidationError.passwordTooLong);
    });
  });
}
