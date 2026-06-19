import '../../../../core/error/failures.dart';
import '../../../../core/error/result.dart';
import '../models/user_model.dart';

class AuthRemoteDataSource {
  // Mock implementation — replace with real Dio calls when backend is ready
  Future<Result<UserModel>> login({
    required String email,
    required String password,
  }) async {
    await Future.delayed(const Duration(milliseconds: 800));

    if (email == 'test@example.com' && password == 'password123') {
      return Success(
        UserModel(
          id: '1',
          name: 'Test User',
          email: email,
          accessToken: 'mock_access_token_${DateTime.now().millisecondsSinceEpoch}',
          refreshToken: 'mock_refresh_token',
        ),
      );
    }

    return const ResultFailure(
      ServerFailure('Invalid email or password', statusCode: 401),
    );
  }

  Future<Result<UserModel>> register({
    required String name,
    required String email,
    required String password,
  }) async {
    await Future.delayed(const Duration(milliseconds: 800));
    return Success(
      UserModel(
        id: '2',
        name: name,
        email: email,
        accessToken: 'mock_access_token_new',
        refreshToken: 'mock_refresh_token_new',
      ),
    );
  }

  Future<Result<void>> forgotPassword(String email) async {
    await Future.delayed(const Duration(milliseconds: 600));
    return const Success(null);
  }

  Future<Result<void>> verifyOtp({
    required String email,
    required String otp,
  }) async {
    await Future.delayed(const Duration(milliseconds: 600));
    if (otp == '123456') return const Success(null);
    return const ResultFailure(ValidationFailure('Invalid OTP'));
  }
}
