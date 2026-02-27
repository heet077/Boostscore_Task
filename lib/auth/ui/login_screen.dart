import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/constants/app_colors.dart';
import '../../core/constants/app_spacing.dart';
import '../../core/constants/app_text_styles.dart';
import '../auth_providers.dart';
import '../data/models/auth_state.dart';

/// Login screen — entry point of the authentication flow.
///
/// Captures the user's email or phone number and initiates
/// the OTP send flow. On success, navigates to the OTP screen.
class LoginScreen extends ConsumerStatefulWidget {
  const LoginScreen({super.key});

  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends ConsumerState<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailPhoneController = TextEditingController();

  @override
  void dispose() {
    _emailPhoneController.dispose();
    super.dispose();
  }

  void _onSendOtp() {
    if (_formKey.currentState?.validate() ?? false) {
      ref
          .read(authStateProvider.notifier)
          .sendOtp(_emailPhoneController.text.trim());
    }
  }

  @override
  Widget build(BuildContext context) {
    final authState = ref.watch(authStateProvider);
    final isLoading = authState.status == AuthStatus.loading;
    final screenSize = MediaQuery.sizeOf(context);
    final isTablet = screenSize.width > 600;

    return Scaffold(
      backgroundColor: AppColors.scaffoldDark,
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: EdgeInsets.symmetric(
              horizontal: isTablet ? screenSize.width * 0.2 : AppSpacing.lg,
            ),
            child: Form(
              key: _formKey,
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // ─── Logo / Brand ──────────────────────────
                  Image.asset('assets/logo.png', height: isTablet ? 80 : 80),
                  const SizedBox(height: AppSpacing.xs),
                  Text(
                    'BoostScore',
                    style: AppTextStyles.heading1.copyWith(
                      color: AppColors.textWhite,
                      fontSize: isTablet ? 36 : 28,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  Text(
                    'Your credit score companion',
                    style: AppTextStyles.subtitle.copyWith(
                      color: AppColors.textMuted,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: AppSpacing.xxl),

                  // ─── Email / Phone Input ───────────────────
                  Text(
                    'Email or Phone Number',
                    style: AppTextStyles.labelLarge.copyWith(
                      color: AppColors.textWhite,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  TextFormField(
                    controller: _emailPhoneController,
                    style: AppTextStyles.bodyLarge.copyWith(
                      color: AppColors.textWhite,
                    ),
                    keyboardType: TextInputType.emailAddress,
                    textInputAction: TextInputAction.done,
                    autovalidateMode: AutovalidateMode.onUserInteraction,
                    inputFormatters: [
                      FilteringTextInputFormatter.deny(RegExp(r'\s')),
                      // Smart formatter: Limit to 10 if numeric, otherwise allow more
                      TextInputFormatter.withFunction((oldValue, newValue) {
                        final isNumeric = RegExp(
                          r'^\d*$',
                        ).hasMatch(newValue.text);
                        if (isNumeric && newValue.text.length > 10) {
                          return oldValue;
                        }
                        return newValue;
                      }),
                    ],
                    decoration: const InputDecoration(
                      hintText: 'Enter email or phone',
                      prefixIcon: Icon(
                        Icons.person_outline,
                        color: AppColors.textMuted,
                      ),
                    ),
                    validator: (value) {
                      final text = value?.trim() ?? '';
                      if (text.isEmpty) {
                        return 'Please enter your email or phone number';
                      }

                      // Check if it's a mobile number (only digits)
                      final isNumeric = RegExp(r'^\d+$').hasMatch(text);
                      if (isNumeric) {
                        if (text.length != 10) {
                          return 'Mobile number must be exactly 10 digits';
                        }
                        return null; // Valid phone
                      }

                      // Check if it's an email
                      final emailRegex = RegExp(
                        r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$',
                        caseSensitive: false,
                      );

                      // If it's not purely numeric but doesn't look like a full email yet
                      if (!text.contains('@') && text.length < 10) {
                        return 'Enter a 10-digit number or valid email';
                      }

                      if (!emailRegex.hasMatch(text)) {
                        return 'Please enter a valid email address';
                      }

                      return null; // Valid email
                    },
                    onFieldSubmitted: (_) => _onSendOtp(),
                  ),
                  const SizedBox(height: AppSpacing.lg),

                  // ─── Error Message ─────────────────────────
                  if (authState.status == AuthStatus.error &&
                      authState.errorMessage != null)
                    Padding(
                      padding: const EdgeInsets.only(bottom: AppSpacing.md),
                      child: Text(
                        authState.errorMessage!,
                        style: AppTextStyles.bodySmall.copyWith(
                          color: AppColors.error,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ),

                  // ─── Send OTP Button ───────────────────────
                  SizedBox(
                    height: AppSpacing.buttonHeight,
                    child: ElevatedButton(
                      onPressed: isLoading ? null : _onSendOtp,
                      child: isLoading
                          ? const SizedBox(
                              width: 24,
                              height: 24,
                              child: CircularProgressIndicator(
                                strokeWidth: 2.5,
                                color: AppColors.textWhite,
                              ),
                            )
                          : Text('Send OTP', style: AppTextStyles.buttonText),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.xl),

                  // ─── Footer ────────────────────────────────
                  Text(
                    'We\'ll send a 6-digit code to verify your identity',
                    style: AppTextStyles.bodySmall.copyWith(
                      color: AppColors.textMuted,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
