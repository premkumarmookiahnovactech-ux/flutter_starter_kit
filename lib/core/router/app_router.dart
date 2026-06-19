import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import '../../features/auth/presentation/bloc/auth_bloc.dart';
import '../../features/auth/presentation/bloc/auth_state.dart';
import '../../features/auth/presentation/pages/forgot_password_page.dart';
import '../../features/auth/presentation/pages/login_page.dart';
import '../../features/auth/presentation/pages/otp_page.dart';
import '../../features/auth/presentation/pages/register_page.dart';
import '../../features/home/presentation/pages/home_page.dart';
import '../../features/splash/presentation/pages/splash_page.dart';
import 'app_routes.dart';

class AppRouter {
  static GoRouter create(BuildContext context) {
    return GoRouter(
      initialLocation: AppRoutes.splash,
      redirect: (ctx, state) {
        final authState = ctx.read<AuthBloc>().state;
        final isAuthenticated = authState is AuthAuthenticated;
        final isAuthRoute = [
          AppRoutes.login,
          AppRoutes.register,
          AppRoutes.forgotPassword,
          AppRoutes.otp,
          AppRoutes.splash,
        ].contains(state.matchedLocation);

        if (isAuthenticated && isAuthRoute && state.matchedLocation != AppRoutes.splash) {
          return AppRoutes.home;
        }
        return null;
      },
      routes: [
        GoRoute(
          path: AppRoutes.splash,
          builder: (_, __) => const SplashPage(),
        ),
        GoRoute(
          path: AppRoutes.login,
          builder: (_, __) => const LoginPage(),
        ),
        GoRoute(
          path: AppRoutes.register,
          builder: (_, __) => const RegisterPage(),
        ),
        GoRoute(
          path: AppRoutes.forgotPassword,
          builder: (_, __) => const ForgotPasswordPage(),
        ),
        GoRoute(
          path: AppRoutes.otp,
          builder: (_, state) {
            final extra = state.extra as Map<String, dynamic>?;
            return OtpPage(email: extra?['email'] ?? '');
          },
        ),
        GoRoute(
          path: AppRoutes.home,
          builder: (_, __) => const HomePage(),
        ),
      ],
      errorBuilder: (_, state) => Scaffold(
        body: Center(child: Text('Page not found: ${state.error}')),
      ),
    );
  }
}
