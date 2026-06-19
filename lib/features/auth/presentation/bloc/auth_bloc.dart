import 'package:flutter_bloc/flutter_bloc.dart';
import '../../domain/usecases/auth_usecases.dart';
import 'auth_event.dart';
import 'auth_state.dart';

class AuthBloc extends Bloc<AuthEvent, AuthState> {
  final LoginUseCase _login;
  final RegisterUseCase _register;
  final ForgotPasswordUseCase _forgotPassword;
  final VerifyOtpUseCase _verifyOtp;
  final LogoutUseCase _logout;

  AuthBloc({
    required LoginUseCase login,
    required RegisterUseCase register,
    required ForgotPasswordUseCase forgotPassword,
    required VerifyOtpUseCase verifyOtp,
    required LogoutUseCase logout,
  })  : _login = login,
        _register = register,
        _forgotPassword = forgotPassword,
        _verifyOtp = verifyOtp,
        _logout = logout,
        super(const AuthInitial()) {
    on<LoginRequested>(_onLogin);
    on<RegisterRequested>(_onRegister);
    on<ForgotPasswordRequested>(_onForgotPassword);
    on<VerifyOtpRequested>(_onVerifyOtp);
    on<LogoutRequested>(_onLogout);
  }

  Future<void> _onLogin(LoginRequested event, Emitter<AuthState> emit) async {
    emit(const AuthLoading());
    final result = await _login(email: event.email, password: event.password);
    result.fold(
      onSuccess: (user) => emit(AuthAuthenticated(user)),
      onFailure: (f) => emit(AuthFailure(f.message)),
    );
  }

  Future<void> _onRegister(
      RegisterRequested event, Emitter<AuthState> emit) async {
    emit(const AuthLoading());
    final result = await _register(
      name: event.name,
      email: event.email,
      password: event.password,
    );
    result.fold(
      onSuccess: (user) => emit(AuthAuthenticated(user)),
      onFailure: (f) => emit(AuthFailure(f.message)),
    );
  }

  Future<void> _onForgotPassword(
      ForgotPasswordRequested event, Emitter<AuthState> emit) async {
    emit(const AuthLoading());
    final result = await _forgotPassword(event.email);
    result.fold(
      onSuccess: (_) => emit(const AuthEmailSent()),
      onFailure: (f) => emit(AuthFailure(f.message)),
    );
  }

  Future<void> _onVerifyOtp(
      VerifyOtpRequested event, Emitter<AuthState> emit) async {
    emit(const AuthLoading());
    final result = await _verifyOtp(email: event.email, otp: event.otp);
    result.fold(
      onSuccess: (_) => emit(const AuthOtpVerified()),
      onFailure: (f) => emit(AuthFailure(f.message)),
    );
  }

  Future<void> _onLogout(
      LogoutRequested event, Emitter<AuthState> emit) async {
    await _logout();
    emit(const AuthUnauthenticated());
  }
}
