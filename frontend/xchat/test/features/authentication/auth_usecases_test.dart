import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:mocktail/mocktail.dart';
import 'package:xchat/core/errors/failures.dart';
import 'package:xchat/features/authentication/domain/entities/auth_user.dart';
import 'package:xchat/features/authentication/domain/entities/sign_up_result.dart';
import 'package:xchat/features/authentication/domain/repositories/auth_repository.dart';
import 'package:xchat/features/authentication/domain/usecases/auth_usecases.dart';

class _MockAuthRepository extends Mock implements AuthRepository {}

void main() {
  late _MockAuthRepository repository;

  setUp(() => repository = _MockAuthRepository());

  group('SignInWithPhone', () {
    test('rejects numbers that are not international format without calling the backend', () async {
      final result = await SignInWithPhone(repository)('4155550100');

      result.match((f) => expect(f, isA<ValidationFailure>()), (_) => fail('expected a failure'));
      verifyNever(() => repository.sendOtp(any()));
    });

    test('strips spaces, dashes and parentheses before sending', () async {
      when(
        () => repository.sendOtp('+14155550100'),
      ).thenAnswer((_) async => Either<Failure, void>.right(null));

      final result = await SignInWithPhone(repository)('+1 (415) 555-0100');

      expect(result.isRight(), isTrue);
      verify(() => repository.sendOtp('+14155550100')).called(1);
    });
  });

  group('VerifyOtp', () {
    test('rejects codes that are not 4-8 digits', () async {
      final result = await VerifyOtp(repository)(
        const VerifyOtpParams(phone: '+14155550100', code: '12ab'),
      );

      expect(result.isLeft(), isTrue);
      verifyNever(
        () => repository.verifyOtp(
          phone: any(named: 'phone'),
          code: any(named: 'code'),
        ),
      );
    });
  });

  group('SignInWithEmail', () {
    test('normalizes the address before calling the backend', () async {
      const user = AuthUser(id: 'u1', email: 'a@b.co');
      when(
        () => repository.signInWithEmail(email: 'a@b.co', password: 'secret123'),
      ).thenAnswer((_) async => Either<Failure, AuthUser>.right(user));

      final result = await SignInWithEmail(repository)(
        const EmailCredentials(email: '  A@B.Co ', password: 'secret123'),
      );

      expect(result.isRight(), isTrue);
      verify(() => repository.signInWithEmail(email: 'a@b.co', password: 'secret123')).called(1);
    });

    test('rejects a malformed address or empty password', () async {
      final useCase = SignInWithEmail(repository);
      for (final bad in const [
        EmailCredentials(email: 'nope', password: 'x'),
        EmailCredentials(email: 'a@b', password: 'x'),
        EmailCredentials(email: 'a b@c.co', password: 'x'),
        EmailCredentials(email: 'a@b.co', password: ''),
      ]) {
        expect((await useCase(bad)).isLeft(), isTrue, reason: '${bad.email} / ${bad.password}');
      }
      verifyNever(
        () => repository.signInWithEmail(
          email: any(named: 'email'),
          password: any(named: 'password'),
        ),
      );
    });
  });

  group('SignUpWithEmail', () {
    test('enforces the minimum password length and does not trim the password', () async {
      final useCase = SignUpWithEmail(repository);
      expect(
        (await useCase(const EmailCredentials(email: 'a@b.co', password: '1234567'))).isLeft(),
        isTrue,
      );
      // 8 characters including a trailing space is accepted as-is (passwords are never trimmed).
      when(() => repository.signUpWithEmail(email: 'a@b.co', password: '1234567 ')).thenAnswer(
        (_) async => Either<Failure, SignUpResult>.right(const ConfirmationRequired('a@b.co')),
      );
      final ok = await useCase(const EmailCredentials(email: 'a@b.co', password: '1234567 '));
      expect(ok.isRight(), isTrue);
    });
  });
}
