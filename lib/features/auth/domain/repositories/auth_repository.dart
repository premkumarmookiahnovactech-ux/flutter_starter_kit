import '../../../../core/error/result.dart';
import '../entities/user.dart';

abstract class AuthRepository {
  Future<Result<User>> login({required String email, required String password});
  Future<Result<User>> register({required String name, required String email, required String password});
  Future<Result<void>> forgotPassword(String email);
  Future<Result<void>> verifyOtp({required String email, required String otp});
  Future<Result<void>> logout();
  Future<bool> isAuthenticated();
}
