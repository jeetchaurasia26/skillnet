import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:pinput/pinput.dart';
import 'package:skillnet/core/constants/app_colors.dart';
import 'package:skillnet/core/constants/app_spacing.dart';
import 'package:skillnet/core/constants/app_typography.dart';
import 'package:skillnet/core/router/app_router.dart';
import '../providers/auth_provider.dart';
import '../widgets/auth_widgets.dart';

class OtpVerifyScreen extends ConsumerStatefulWidget {
  final String phoneNumber;
  const OtpVerifyScreen({super.key, required this.phoneNumber});

  @override
  ConsumerState<OtpVerifyScreen> createState() => _OtpVerifyScreenState();
}

class _OtpVerifyScreenState extends ConsumerState<OtpVerifyScreen> {
  final _pinController = TextEditingController();
  int _secondsLeft = 60;
  Timer? _timer;
  bool _canResend = false;
  String _verificationId = '';

  @override
  void initState() {
    super.initState();
    _startTimer();
    // verificationId passed via GoRouter extra
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final extra = GoRouterState.of(context).extra;
    if (extra is String) _verificationId = extra;
  }

  void _startTimer() {
    _secondsLeft = 60;
    _canResend = false;
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 1), (t) {
      if (_secondsLeft <= 0) {
        t.cancel();
        if (mounted) setState(() => _canResend = true);
      } else {
        if (mounted) setState(() => _secondsLeft--);
      }
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    _pinController.dispose();
    super.dispose();
  }

  Future<void> _verify() async {
    final otp = _pinController.text.trim();
    if (otp.length != 6) return;

    final ok = await ref.read(authNotifierProvider.notifier).verifyOtp(
          phoneNumber: widget.phoneNumber,
          otp: otp,
          verificationId: _verificationId,
        );
    if (!ok || !mounted) return;

    // Check if user already has profile
    final user = await ref.read(currentUserProvider.future);
    if (!mounted) return;

    if (user != null && user.hasCompletedOnboarding) {
      context.go(AppRoutes.home);
    } else {
      context.go(AppRoutes.accountType);
    }
  }

  Future<void> _resend() async {
    if (!_canResend) return;
    final ok = await ref.read(authNotifierProvider.notifier).sendOtp(widget.phoneNumber);
    if (ok) _startTimer();
  }

  @override
  Widget build(BuildContext context) {
    final authState = ref.watch(authNotifierProvider);

    ref.listen(authNotifierProvider, (_, next) {
      if (next.hasError) {
        _pinController.clear();
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          content: Text(next.failure!.message),
          backgroundColor: AppColors.error,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
          margin: const EdgeInsets.all(16),
        ));
      }
    });

    // Pinput theme
    final defaultPinTheme = PinTheme(
      width: 52,
      height: 60,
      textStyle: AppTypography.headlineSmall.copyWith(
        color: AppColors.textPrimary,
        fontWeight: FontWeight.w700,
      ),
      decoration: BoxDecoration(
        color: AppColors.bgElevated,
        borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
        border: Border.all(color: AppColors.borderDefault),
      ),
    );

    final focusedPinTheme = defaultPinTheme.copyWith(
      decoration: defaultPinTheme.decoration!.copyWith(
        border: Border.all(color: AppColors.primary, width: 2),
        boxShadow: [
          BoxShadow(color: AppColors.primaryGlow, blurRadius: 12, spreadRadius: 2),
        ],
      ),
    );

    final submittedPinTheme = defaultPinTheme.copyWith(
      decoration: defaultPinTheme.decoration!.copyWith(
        color: AppColors.primarySurface,
        border: Border.all(color: AppColors.primary),
      ),
    );

    return Scaffold(
      backgroundColor: AppColors.bgBase,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 20),
          onPressed: () => context.pop(),
        ),
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.pagePadding),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              const SizedBox(height: AppSpacing.xl),

              // ── Header ──────────────────────────────────────────────
              Align(
                alignment: Alignment.centerLeft,
                child: Text('Verify OTP',
                    style: AppTypography.headlineMedium
                        .copyWith(fontWeight: FontWeight.w700))
                    .animate().fadeIn(duration: 400.ms).slideY(begin: 0.2),
              ),

              const SizedBox(height: 8),

              Align(
                alignment: Alignment.centerLeft,
                child: RichText(
                  text: TextSpan(
                    style: AppTypography.bodyMedium
                        .copyWith(color: AppColors.textTertiary),
                    children: [
                      const TextSpan(text: 'Code sent to '),
                      TextSpan(
                        text: widget.phoneNumber,
                        style: AppTypography.bodyMedium.copyWith(
                          color: AppColors.textPrimary,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
              ).animate(delay: 100.ms).fadeIn(),

              const SizedBox(height: AppSpacing.xl2),

              // ── OTP PIN input ────────────────────────────────────────
              Pinput(
                controller: _pinController,
                length: 6,
                autofocus: true,
                defaultPinTheme: defaultPinTheme,
                focusedPinTheme: focusedPinTheme,
                submittedPinTheme: submittedPinTheme,
                onCompleted: (_) => _verify(),
              ).animate(delay: 200.ms).fadeIn().slideY(begin: 0.2, end: 0),

              const SizedBox(height: 24),

              // ── Resend timer ─────────────────────────────────────────
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text("Didn't receive the code? ",
                      style: AppTypography.bodySmall
                          .copyWith(color: AppColors.textTertiary)),
                  GestureDetector(
                    onTap: _canResend ? _resend : null,
                    child: Text(
                      _canResend ? 'Resend' : 'Resend in ${_secondsLeft}s',
                      style: AppTypography.bodySmall.copyWith(
                        color: _canResend
                            ? AppColors.primary
                            : AppColors.textDisabled,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),

              const Spacer(),

              // ── Verify CTA ────────────────────────────────────────────
              SrnPrimaryButton(
                label: 'Verify & Continue',
                isLoading: authState.isLoading,
                onPressed: _verify,
              ).animate(delay: 300.ms).fadeIn().slideY(begin: 0.3, end: 0),

              const SizedBox(height: AppSpacing.xl2),
            ],
          ),
        ),
      ),
    );
  }
}
