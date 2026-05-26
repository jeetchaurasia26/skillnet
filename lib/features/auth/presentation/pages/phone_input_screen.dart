import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:skillnet/core/constants/app_colors.dart';
import 'package:skillnet/core/constants/app_spacing.dart';
import 'package:skillnet/core/constants/app_typography.dart';
import 'package:skillnet/core/router/app_router.dart';
import '../providers/auth_provider.dart';
import '../widgets/auth_widgets.dart';

class PhoneInputScreen extends ConsumerStatefulWidget {
  const PhoneInputScreen({super.key});

  @override
  ConsumerState<PhoneInputScreen> createState() => _PhoneInputScreenState();
}

class _PhoneInputScreenState extends ConsumerState<PhoneInputScreen> {
  final _formKey = GlobalKey<FormState>();
  final _phoneController = TextEditingController();
  String _dialCode = '+91';
  String _verificationId = '';

  final List<Map<String, String>> _dialCodes = const [
    {'flag': '🇮🇳', 'code': '+91', 'country': 'India'},
    {'flag': '🇺🇸', 'code': '+1', 'country': 'United States'},
    {'flag': '🇬🇧', 'code': '+44', 'country': 'United Kingdom'},
    {'flag': '🇦🇪', 'code': '+971', 'country': 'UAE'},
    {'flag': '🇸🇬', 'code': '+65', 'country': 'Singapore'},
    {'flag': '🇦🇺', 'code': '+61', 'country': 'Australia'},
    {'flag': '🇨🇦', 'code': '+1', 'country': 'Canada'},
  ];

  @override
  void dispose() {
    _phoneController.dispose();
    super.dispose();
  }

  Future<void> _sendOtp() async {
    if (!_formKey.currentState!.validate()) return;
    final phone = '$_dialCode${_phoneController.text.trim()}';

    final ok = await ref.read(authNotifierProvider.notifier).sendOtp(phone);
    if (ok && mounted) {
      context.push(
        '${AppRoutes.otpVerify}?phone=${Uri.encodeComponent(phone)}',
        extra: _verificationId,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final authState = ref.watch(authNotifierProvider);

    ref.listen(authNotifierProvider, (_, next) {
      if (next.hasError) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          content: Text(next.failure!.message),
          backgroundColor: AppColors.error,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
          margin: const EdgeInsets.all(16),
        ));
      }
    });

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
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: AppSpacing.xl),

                Text('Enter your\nPhone Number',
                    style: AppTypography.headlineMedium.copyWith(
                      fontWeight: FontWeight.w700,
                      height: 1.25,
                    ))
                    .animate().fadeIn(duration: 400.ms).slideY(begin: 0.2, end: 0),

                const SizedBox(height: 8),

                Text(
                  "We'll send a 6-digit verification code",
                  style: AppTypography.bodyMedium.copyWith(color: AppColors.textTertiary),
                ).animate(delay: 100.ms).fadeIn(),

                const SizedBox(height: AppSpacing.xl2),

                // ── Phone input row ──────────────────────────────────
                Row(
                  children: [
                    // Dial code picker
                    GestureDetector(
                      onTap: _showDialCodePicker,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: AppSpacing.md, vertical: AppSpacing.base),
                        decoration: BoxDecoration(
                          color: AppColors.bgElevated,
                          borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
                          border: Border.all(color: AppColors.borderDefault),
                        ),
                        child: Row(
                          children: [
                            Text(_dialCodes.firstWhere(
                                (d) => d['code'] == _dialCode,
                                orElse: () => _dialCodes.first)['flag']!,
                                style: const TextStyle(fontSize: 22)),
                            const SizedBox(width: 6),
                            Text(_dialCode,
                                style: AppTypography.bodyMedium
                                    .copyWith(color: AppColors.textPrimary)),
                            const SizedBox(width: 4),
                            const Icon(Icons.keyboard_arrow_down_rounded,
                                color: AppColors.textTertiary, size: 18),
                          ],
                        ),
                      ),
                    ),

                    const SizedBox(width: 12),

                    // Phone number field
                    Expanded(
                      child: TextFormField(
                        controller: _phoneController,
                        keyboardType: TextInputType.phone,
                        inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                        autofocus: true,
                        style: AppTypography.bodyLarge
                            .copyWith(color: AppColors.textPrimary),
                        decoration: InputDecoration(
                          hintText: '98765 43210',
                          hintStyle: AppTypography.bodyLarge
                              .copyWith(color: AppColors.textDisabled),
                        ),
                        validator: (v) {
                          if (v == null || v.trim().isEmpty) {
                            return 'Enter your phone number';
                          }
                          if (v.trim().length < 8) return 'Too short';
                          return null;
                        },
                        onFieldSubmitted: (_) => _sendOtp(),
                      ),
                    ),
                  ],
                ).animate(delay: 200.ms).fadeIn().slideY(begin: 0.2, end: 0),

                const SizedBox(height: 12),

                Text(
                  'Standard message and data rates may apply.',
                  style: AppTypography.labelSmall
                      .copyWith(color: AppColors.textDisabled),
                ),

                const Spacer(),

                // ── CTA Button ────────────────────────────────────────
                SrnPrimaryButton(
                  label: 'Send OTP',
                  isLoading: authState.isLoading,
                  onPressed: _sendOtp,
                )
                    .animate(delay: 300.ms)
                    .fadeIn(duration: 400.ms)
                    .slideY(begin: 0.3, end: 0),

                const SizedBox(height: AppSpacing.xl2),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _showDialCodePicker() {
    showModalBottomSheet(
      context: context,
      backgroundColor: AppColors.bgElevated,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (_) => Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const SizedBox(height: 12),
          Container(
            width: 40,
            height: 4,
            decoration: BoxDecoration(
              color: AppColors.borderDefault,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          const SizedBox(height: 16),
          Text('Select Country Code', style: AppTypography.titleMedium),
          const SizedBox(height: 12),
          ..._dialCodes.map((d) => ListTile(
                leading: Text(d['flag']!, style: const TextStyle(fontSize: 24)),
                title: Text(d['country']!, style: AppTypography.bodyMedium),
                trailing: Text(d['code']!,
                    style: AppTypography.bodyMedium
                        .copyWith(color: AppColors.primary)),
                onTap: () {
                  setState(() => _dialCode = d['code']!);
                  Navigator.pop(context);
                },
              )),
          const SizedBox(height: 20),
        ],
      ),
    );
  }
}
