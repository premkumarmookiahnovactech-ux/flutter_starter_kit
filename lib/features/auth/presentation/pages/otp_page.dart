import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/router/app_routes.dart';
import '../../../../core/theme/app_theme_data.dart';
import '../../../../core/utils/extensions/app_extensions.dart';
import '../../../../core/widgets/buttons/app_buttons.dart';
import '../../../../core/widgets/inputs/app_inputs.dart';
import '../bloc/auth_bloc.dart';
import '../bloc/auth_event.dart';
import '../bloc/auth_state.dart';

class OtpPage extends StatefulWidget {
  final String email;
  const OtpPage({super.key, required this.email});

  @override
  State<OtpPage> createState() => _OtpPageState();
}

class _OtpPageState extends State<OtpPage> {
  String _otp = '';

  @override
  Widget build(BuildContext context) {
    return BlocListener<AuthBloc, AuthState>(
      listener: (context, state) {
        if (state is AuthOtpVerified) {
          context.showSnackBar('Verified successfully!');
          context.go(AppRoutes.home);
        } else if (state is AuthFailure) {
          context.showSnackBar(state.message, isError: true);
        }
      },
      child: Scaffold(
        appBar: AppBar(title: Text('auth.otp_title'.tr())),
        body: SafeArea(
          child: Center(
            child: Padding(
              padding: const EdgeInsets.all(AppSpacing.lg),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 480),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      'auth.otp_subtitle'.tr(),
                      style: context.textTheme.bodyLarge,
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    Text(
                      widget.email,
                      style: context.textTheme.titleMedium,
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: AppSpacing.xl),
                    OTPField(
                      onCompleted: (otp) => setState(() => _otp = otp),
                    ),
                    const SizedBox(height: AppSpacing.xl),
                    BlocBuilder<AuthBloc, AuthState>(
                      builder: (context, state) => PrimaryButton(
                        label: 'auth.verify'.tr(),
                        isLoading: state is AuthLoading,
                        onPressed: _otp.length == 6
                            ? () => context.read<AuthBloc>().add(
                                  VerifyOtpRequested(
                                    email: widget.email,
                                    otp: _otp,
                                  ),
                                )
                            : null,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.md),
                    TextButton(
                      onPressed: () => context.read<AuthBloc>().add(
                            ForgotPasswordRequested(widget.email),
                          ),
                      child: Text('auth.resend_otp'.tr()),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
