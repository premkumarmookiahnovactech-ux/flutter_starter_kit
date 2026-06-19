import '../../../../core/error/failures.dart';
import '../../../../core/error/result.dart';
import '../../../../core/storage/secure_storage_service.dart';
import '../../domain/entities/user.dart';
import '../../domain/repositories/auth_repository.dart';
import '../datasources/auth_remote_datasource.dart';

class AuthRepositoryImpl implements AuthRepository {
  final AuthRemoteDataSource _remote;
  final SecureStorageService _storage;

  AuthRepositoryImpl(this._remote, this._storage);

  @override
  Future<Result<User>> login({
    required String email,
    required String password,
  }) async {
    try {
      final result = await _remote.login(email: email, password: password);
      return result.fold(
        onSuccess: (user) async {
          if (user.accessToken != null) {
            await _storage.saveAccessToken(user.accessToken!);
          }
          if (user.refreshToken != null) {
            await _storage.saveRefreshToken(user.refreshToken!);
          }
          return Success(user);
        },
        onFailure: (f) => ResultFailure(f),
      );
    } catch (e) {
      return ResultFailure(UnknownFailure(e.toString()));
    }
  }

  @override
  Future<Result<User>> register({
    required String name,
    required String email,
    required String password,
  }) async {
    try {
      final result = await _remote.register(name: name, email: email, password: password);
      return result.fold(
        onSuccess: (user) async {
          if (user.accessToken != null) {
            await _storage.saveAccessToken(user.accessToken!);
          }
          return Success(user);
        },
        onFailure: (f) => ResultFailure(f),
      );
    } catch (e) {
      return ResultFailure(UnknownFailure(e.toString()));
    }
  }

  @override
  Future<Result<void>> forgotPassword(String email) =>
      _remote.forgotPassword(email);

  @override
  Future<Result<void>> verifyOtp({
    required String email,
    required String otp,
  }) =>
      _remote.verifyOtp(email: email, otp: otp);

  @override
  Future<Result<void>> logout() async {
    await _storage.clearAll();
    return const Success(null);
  }

  @override
  Future<bool> isAuthenticated() async {
    final token = await _storage.getAccessToken();
    return token != null && token.isNotEmpty;
  }
}
