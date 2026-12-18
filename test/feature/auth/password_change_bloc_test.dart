import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rentrella/core/enum/form_status.dart';
import 'package:rentrella/core/network/api_exception.dart';
import 'package:rentrella/feature/auth/core/auth_validators.dart';
import 'package:rentrella/feature/auth/core/data/repositories/mock_auth_repository.dart';
import 'package:rentrella/feature/auth/password_change/bloc/password_change_bloc.dart';

class _UnregisteredRepository extends MockAuthRepository {
  @override
  Future<void> sendVerificationCode({required String email}) async =>
      throw const ApiException(AuthErrors.emailNotRegistered);
}

void main() {
  PasswordChangeBloc build() =>
      PasswordChangeBloc(authRepository: MockAuthRepository());

  const fill = [
    PasswordChangeEmailChanged('s12345@gsm.hs.kr'),
    PasswordChangePasswordChanged('abc12345'),
    PasswordChangePasswordConfirmChanged('abc12345'),
  ];

  blocTest<PasswordChangeBloc, PasswordChangeState>(
    '인증번호가 틀리면 인증번호 칸에 오류를 보이고 비밀번호 입력은 유지한다',
    build: build,
    act: (bloc) {
      for (final e in fill) {
        bloc.add(e);
      }
      bloc
        ..add(const PasswordChangeCodeChanged('000000'))
        ..add(const PasswordChangeSubmitted());
    },
    verify: (bloc) {
      expect(bloc.state.status, FormStatus.failure);
      expect(bloc.state.codeError, AuthErrors.codeInvalid);
      expect(bloc.state.password, 'abc12345');
      expect(bloc.state.passwordConfirm, 'abc12345');
    },
  );

  blocTest<PasswordChangeBloc, PasswordChangeState>(
    '인증번호를 비우고 제출하면 입력 안내를 보이고 서버에 보내지 않는다',
    build: build,
    act: (bloc) {
      for (final e in fill) {
        bloc.add(e);
      }
      bloc.add(const PasswordChangeSubmitted());
    },
    verify: (bloc) {
      expect(bloc.state.codeError, AuthErrors.codeRequired);
      expect(bloc.state.status, isNot(FormStatus.success));
    },
  );

  blocTest<PasswordChangeBloc, PasswordChangeState>(
    '가입 안 된 이메일은 인증번호를 받을 때 이메일 칸에 오류를 보인다',
    build: () => PasswordChangeBloc(authRepository: _UnregisteredRepository()),
    act: (bloc) => bloc
      ..add(const PasswordChangeEmailChanged('s12345@gsm.hs.kr'))
      ..add(const PasswordChangeCodeRequested()),
    verify: (bloc) {
      expect(bloc.state.codeSent, isFalse);
      expect(bloc.state.emailError, AuthErrors.emailNotRegistered);
    },
  );

  blocTest<PasswordChangeBloc, PasswordChangeState>(
    '이메일 형식이 틀리면 인증번호를 보내지 않는다',
    build: build,
    act: (bloc) => bloc.add(const PasswordChangeCodeRequested()),
    verify: (bloc) {
      expect(bloc.state.codeSent, isFalse);
      expect(bloc.state.emailError, AuthErrors.email);
    },
  );

  blocTest<PasswordChangeBloc, PasswordChangeState>(
    '모든 입력이 올바르면 success가 된다',
    build: build,
    act: (bloc) {
      for (final e in fill) {
        bloc.add(e);
      }
      bloc
        ..add(const PasswordChangeCodeChanged(MockAuthRepository.mockCode))
        ..add(const PasswordChangeSubmitted());
    },
    verify: (bloc) => expect(bloc.state.status, FormStatus.success),
  );
}
