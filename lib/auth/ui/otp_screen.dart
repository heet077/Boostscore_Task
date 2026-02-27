import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/constants/app_colors.dart';
import '../../core/constants/app_spacing.dart';
import '../../core/constants/app_text_styles.dart';
import '../auth_providers.dart';
import '../data/models/auth_state.dart';

/// OTP verification screen — second step of the auth flow.
///
/// Displays 6 individual digit input fields for the OTP code.
/// On successful verification, the auth provider stores the token
/// and the router redirects to the dashboard.
class OtpScreen extends ConsumerStatefulWidget {
  const OtpScreen({super.key});

  @override
  ConsumerState<OtpScreen> createState() => _OtpScreenState();
}

class _OtpScreenState extends ConsumerState<OtpScreen> {
  /// Controllers for each of the 6 OTP digit fields.
  final List<TextEditingController> _controllers = List.generate(
    6,
    (_) => TextEditingController(),
  );

  /// Focus nodes for each digit field — enables auto-advance.
  final List<FocusNode> _focusNodes = List.generate(6, (_) => FocusNode());

  @override
  void dispose() {
    for (final controller in _controllers) {
      controller.dispose();
    }
    for (final node in _focusNodes) {
      node.dispose();
    }
    super.dispose();
  }

  /// Concatenates all 6 digit fields into a single OTP string.
  String get _otpCode => _controllers.map((c) => c.text).join();

  /// Returns true when all 6 fields have exactly 1 digit.
  bool get _isOtpComplete => _controllers.every((c) => c.text.length == 1);

  void _onVerify() {
    if (_isOtpComplete) {
      ref.read(authStateProvider.notifier).verifyOtp(_otpCode);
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
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios, color: AppColors.textWhite),
          onPressed: () {
            // Reset to unauthenticated so user can re-enter credentials
            ref.read(authStateProvider.notifier).logout();
          },
        ),
      ),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: EdgeInsets.symmetric(
              horizontal: isTablet ? screenSize.width * 0.2 : AppSpacing.lg,
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // ─── Title ─────────────────────────────────
                Image.asset('assets/logo.png', height: isTablet ? 64 : 64),
                const SizedBox(height: AppSpacing.xs),
                Text(
                  'Verify OTP',
                  style: AppTextStyles.heading2.copyWith(
                    color: AppColors.textWhite,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: AppSpacing.sm),
                Text(
                  'Enter the 6-digit code sent to\n${authState.emailOrPhone ?? ''}',
                  style: AppTextStyles.subtitle.copyWith(
                    color: AppColors.textMuted,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: AppSpacing.xl),

                // ─── OTP Input Fields ──────────────────────
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: List.generate(6, (index) {
                    return Container(
                      width: isTablet ? 56 : 46,
                      height: isTablet ? 64 : 54,
                      margin: EdgeInsets.symmetric(
                        horizontal: isTablet ? 6 : 4,
                      ),
                      child: TextFormField(
                        controller: _controllers[index],
                        focusNode: _focusNodes[index],
                        style: AppTextStyles.heading3.copyWith(
                          color: AppColors.textWhite,
                          fontSize: isTablet ? 22 : 20,
                        ),
                        textAlign: TextAlign.center,
                        keyboardType: TextInputType.number,
                        inputFormatters: [
                          LengthLimitingTextInputFormatter(1),
                          FilteringTextInputFormatter.digitsOnly,
                        ],
                        decoration: InputDecoration(
                          contentPadding: EdgeInsets.zero,
                          counterText: '',
                          enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(
                              AppSpacing.radiusMd,
                            ),
                            borderSide: const BorderSide(
                              color: AppColors.primaryLight,
                              width: 1.5,
                            ),
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(
                              AppSpacing.radiusMd,
                            ),
                            borderSide: const BorderSide(
                              color: AppColors.accent,
                              width: 2,
                            ),
                          ),
                          filled: true,
                          fillColor: AppColors.cardDark,
                        ),
                        onChanged: (value) {
                          // Auto-advance to next field
                          if (value.length == 1 && index < 5) {
                            _focusNodes[index + 1].requestFocus();
                          }
                          // Auto-submit when all 6 digits entered
                          if (_isOtpComplete) {
                            _onVerify();
                          }
                          setState(() {}); // Update button state
                        },
                      ),
                    );
                  }),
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

                // ─── Verify Button ──────────────────────────
                Padding(
                  padding: EdgeInsets.symmetric(horizontal: isTablet ? 40 : 0),
                  child: SizedBox(
                    height: AppSpacing.buttonHeight,
                    child: ElevatedButton(
                      onPressed: (isLoading || !_isOtpComplete)
                          ? null
                          : _onVerify,
                      child: isLoading
                          ? const SizedBox(
                              width: 24,
                              height: 24,
                              child: CircularProgressIndicator(
                                strokeWidth: 2.5,
                                color: AppColors.textWhite,
                              ),
                            )
                          : Text('Verify', style: AppTextStyles.buttonText),
                    ),
                  ),
                ),
                const SizedBox(height: AppSpacing.lg),

                // ─── Resend Hint ────────────────────────────
                Text(
                  'Didn\'t receive the code? Try any 6 digits.',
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
    );
  }
}
