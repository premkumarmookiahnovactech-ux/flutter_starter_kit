import '../../../../core/error/result.dart';
import '../entities/user.dart';
import '../repositories/auth_repository.dart';

class LoginUseCase {
  final AuthRepository _repo;
  LoginUseCase(this._repo);

  Future<Result<User>> call({required String email, required String password}) =>
      _repo.login(email: email, password: password);
}

class RegisterUseCase {
  final AuthRepository _repo;
  RegisterUseCase(this._repo);

  Future<Result<User>> call({
    required String name,
    required String email,
    required String password,
  }) =>
      _repo.register(name: name, email: email, password: password);
}

class ForgotPasswordUseCase {
  final AuthRepository _repo;
  ForgotPasswordUseCase(this._repo);

  Future<Result<void>> call(String email) => _repo.forgotPassword(email);
}

class VerifyOtpUseCase {
  final AuthRepository _repo;
  VerifyOtpUseCase(this._repo);

  Future<Result<void>> call({required String email, required String otp}) =>
      _repo.verifyOtp(email: email, otp: otp);
}

class LogoutUseCase {
  final AuthRepository _repo;
  LogoutUseCase(this._repo);

  Future<Result<void>> call() => _repo.logout();
}

class IsAuthenticatedUseCase {
  final AuthRepository _repo;
  IsAuthenticatedUseCase(this._repo);

  Future<bool> call() => _repo.isAuthenticated();
}
