import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:skillnet/core/constants/app_colors.dart';
import 'package:skillnet/core/constants/app_spacing.dart';
import 'package:skillnet/core/constants/app_typography.dart';
import 'package:skillnet/core/router/app_router.dart';
import 'package:skillnet/core/utils/validators.dart';
import '../../domain/entities/user_entity.dart';
import '../providers/auth_provider.dart';
import '../widgets/auth_widgets.dart';

// ════════════════════════════════════════════════════════════════════════════════
// BUSINESS ONBOARDING
// ════════════════════════════════════════════════════════════════════════════════
class OnboardingBusinessScreen extends ConsumerStatefulWidget {
  const OnboardingBusinessScreen({super.key});
  @override
  ConsumerState<OnboardingBusinessScreen> createState() =>
      _OnboardingBusinessScreenState();
}

class _OnboardingBusinessScreenState
    extends ConsumerState<OnboardingBusinessScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameCtrl = TextEditingController();
  final _bizNameCtrl = TextEditingController();
  final _cityCtrl = TextEditingController();
  int _step = 0;

  @override
  void dispose() {
    _nameCtrl.dispose();
    _bizNameCtrl.dispose();
    _cityCtrl.dispose();
    super.dispose();
  }

  Future<void> _finish() async {
    if (!_formKey.currentState!.validate()) return;
    final ok = await ref.read(authNotifierProvider.notifier).createProfile(
          fullName: _nameCtrl.text.trim(),
          primaryAccountType: AccountType.business,
        );
    if (ok && mounted) context.go(AppRoutes.home);
  }

  @override
  Widget build(BuildContext context) {
    final authState = ref.watch(authNotifierProvider);
    return _OnboardingScaffold(
      title: 'Set up your\nBusiness Profile',
      subtitle: 'Let top digital talent find you',
      totalSteps: 2,
      currentStep: _step,
      isLoading: authState.isLoading,
      onBack: _step > 0 ? () => setState(() => _step--) : null,
      onContinue: () {
        if (_step == 0) {
          if (_nameCtrl.text.trim().isEmpty) return;
          setState(() => _step = 1);
        } else {
          _finish();
        }
      },
      child: Form(
        key: _formKey,
        child: Column(
          children: [
            if (_step == 0) ...[
              SrnTextField(
                label: 'Your Full Name',
                hint: 'Rahul Sharma',
                controller: _nameCtrl,
                autofocus: true,
                validator: AppValidators.validateName,
                textInputAction: TextInputAction.next,
              ),
              const SizedBox(height: 16),
              SrnTextField(
                label: 'Business / Startup Name',
                hint: 'Acme Technologies',
                controller: _bizNameCtrl,
                textInputAction: TextInputAction.next,
              ),
            ] else ...[
              SrnTextField(
                label: 'City',
                hint: 'Bengaluru',
                controller: _cityCtrl,
                autofocus: true,
                textInputAction: TextInputAction.done,
                onSubmitted: (_) => _finish(),
              ),
              const SizedBox(height: 16),
              _FeatureHighlight(
                icon: Icons.flash_on_rounded,
                title: 'Post requirements instantly',
                subtitle: 'Connect with 10,000+ verified digital professionals',
              ),
            ],
          ],
        ),
      ),
    );
  }
}

// ════════════════════════════════════════════════════════════════════════════════
// CUSTOMER ONBOARDING
// ════════════════════════════════════════════════════════════════════════════════
class OnboardingCustomerScreen extends ConsumerStatefulWidget {
  const OnboardingCustomerScreen({super.key});
  @override
  ConsumerState<OnboardingCustomerScreen> createState() =>
      _OnboardingCustomerScreenState();
}

class _OnboardingCustomerScreenState
    extends ConsumerState<OnboardingCustomerScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameCtrl = TextEditingController();
  final _cityCtrl = TextEditingController();

  @override
  void dispose() {
    _nameCtrl.dispose();
    _cityCtrl.dispose();
    super.dispose();
  }

  Future<void> _finish() async {
    if (!_formKey.currentState!.validate()) return;
    final ok = await ref.read(authNotifierProvider.notifier).createProfile(
          fullName: _nameCtrl.text.trim(),
          primaryAccountType: AccountType.customer,
        );
    if (ok && mounted) context.go(AppRoutes.home);
  }

  @override
  Widget build(BuildContext context) {
    final authState = ref.watch(authNotifierProvider);
    return _OnboardingScaffold(
      title: 'Find the right\nService Provider',
      subtitle: 'Tell us a bit about yourself',
      totalSteps: 1,
      currentStep: 0,
      isLoading: authState.isLoading,
      onContinue: _finish,
      child: Form(
        key: _formKey,
        child: Column(
          children: [
            SrnTextField(
              label: 'Your Full Name',
              hint: 'Priya Mehta',
              controller: _nameCtrl,
              autofocus: true,
              validator: AppValidators.validateName,
              textInputAction: TextInputAction.next,
            ),
            const SizedBox(height: 16),
            SrnTextField(
              label: 'Your City',
              hint: 'Mumbai',
              controller: _cityCtrl,
              textInputAction: TextInputAction.done,
              onSubmitted: (_) => _finish(),
            ),
            const SizedBox(height: 20),
            _FeatureHighlight(
              icon: Icons.location_on_rounded,
              title: 'Find providers near you',
              subtitle: 'Electricians, plumbers, cleaners, artists & more',
            ),
          ],
        ),
      ),
    );
  }
}

// ════════════════════════════════════════════════════════════════════════════════
// DIGITAL / SERVICE PROVIDER ONBOARDING (shared)
// ════════════════════════════════════════════════════════════════════════════════
class OnboardingProviderScreen extends ConsumerStatefulWidget {
  final bool isDigital;
  const OnboardingProviderScreen({super.key, required this.isDigital});
  @override
  ConsumerState<OnboardingProviderScreen> createState() =>
      _OnboardingProviderScreenState();
}

class _OnboardingProviderScreenState
    extends ConsumerState<OnboardingProviderScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameCtrl = TextEditingController();
  final _bioCtrl = TextEditingController();
  final _cityCtrl = TextEditingController();
  int _step = 0;

  @override
  void dispose() {
    _nameCtrl.dispose();
    _bioCtrl.dispose();
    _cityCtrl.dispose();
    super.dispose();
  }

  Future<void> _finish() async {
    if (!_formKey.currentState!.validate()) return;
    final ok = await ref.read(authNotifierProvider.notifier).createProfile(
          fullName: _nameCtrl.text.trim(),
          primaryAccountType: widget.isDigital
              ? AccountType.digitalSkill
              : AccountType.serviceProvider,
        );
    if (ok && mounted) context.go(AppRoutes.home);
  }

  @override
  Widget build(BuildContext context) {
    final authState = ref.watch(authNotifierProvider);
    final title = widget.isDigital
        ? 'Showcase your\nDigital Skills'
        : 'Offer your\nLocal Services';
    final subtitle = widget.isDigital
        ? 'Connect with businesses seeking your expertise'
        : 'Get discovered by customers in your area';

    return _OnboardingScaffold(
      title: title,
      subtitle: subtitle,
      totalSteps: 2,
      currentStep: _step,
      isLoading: authState.isLoading,
      onBack: _step > 0 ? () => setState(() => _step--) : null,
      onContinue: () {
        if (_step == 0) {
          if (_nameCtrl.text.trim().isEmpty) return;
          setState(() => _step = 1);
        } else {
          _finish();
        }
      },
      child: Form(
        key: _formKey,
        child: Column(
          children: [
            if (_step == 0) ...[
              SrnTextField(
                label: 'Your Full Name',
                hint: 'Arjun Patel',
                controller: _nameCtrl,
                autofocus: true,
                validator: AppValidators.validateName,
                textInputAction: TextInputAction.next,
              ),
              const SizedBox(height: 16),
              SrnTextField(
                label: 'Your City',
                hint: widget.isDigital ? 'Delhi (or Remote)' : 'Hyderabad',
                controller: _cityCtrl,
                textInputAction: TextInputAction.done,
              ),
            ] else ...[
              SrnTextField(
                label: widget.isDigital ? 'What you do (tagline)' : 'Brief intro',
                hint: widget.isDigital
                    ? 'Full-stack dev · React · Node.js'
                    : 'Professional electrician with 8 years experience',
                controller: _bioCtrl,
                autofocus: true,
                maxLines: 3,
                textInputAction: TextInputAction.done,
              ),
              const SizedBox(height: 20),
              _FeatureHighlight(
                icon: widget.isDigital
                    ? Icons.trending_up_rounded
                    : Icons.near_me_rounded,
                title: widget.isDigital
                    ? 'Get matched with premium clients'
                    : 'Appear in nearby searches',
                subtitle: widget.isDigital
                    ? 'AI-powered matching based on your skills'
                    : 'Customers within 10km can find and contact you',
              ),
            ],
          ],
        ),
      ),
    );
  }
}

// ════════════════════════════════════════════════════════════════════════════════
// SHARED ONBOARDING SCAFFOLD
// ════════════════════════════════════════════════════════════════════════════════
class _OnboardingScaffold extends StatelessWidget {
  final String title;
  final String subtitle;
  final int totalSteps;
  final int currentStep;
  final Widget child;
  final VoidCallback? onContinue;
  final VoidCallback? onBack;
  final bool isLoading;

  const _OnboardingScaffold({
    required this.title,
    required this.subtitle,
    required this.totalSteps,
    required this.currentStep,
    required this.child,
    this.onContinue,
    this.onBack,
    this.isLoading = false,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bgBase,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 20),
          onPressed: onBack ?? () => context.pop(),
        ),
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.pagePadding),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Step indicator
              SrnStepIndicator(total: totalSteps, current: currentStep),

              const SizedBox(height: AppSpacing.xl),

              Text(title,
                  style: AppTypography.headlineMedium.copyWith(
                      fontWeight: FontWeight.w700, height: 1.25))
                  .animate().fadeIn(duration: 400.ms).slideY(begin: 0.2),

              const SizedBox(height: 6),

              Text(subtitle,
                  style: AppTypography.bodyMedium
                      .copyWith(color: AppColors.textTertiary))
                  .animate(delay: 100.ms).fadeIn(),

              const SizedBox(height: AppSpacing.xl2),

              // Form content
              child.animate(delay: 150.ms).fadeIn().slideY(begin: 0.2, end: 0),

              const Spacer(),

              // CTA
              SrnPrimaryButton(
                label: currentStep < totalSteps - 1 ? 'Next' : 'Get Started →',
                isLoading: isLoading,
                onPressed: onContinue,
              ).animate(delay: 300.ms).fadeIn().slideY(begin: 0.3, end: 0),

              const SizedBox(height: AppSpacing.xl2),
            ],
          ),
        ),
      ),
    );
  }
}

// ════════════════════════════════════════════════════════════════════════════════
// FEATURE HIGHLIGHT CARD
// ════════════════════════════════════════════════════════════════════════════════
class _FeatureHighlight extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;

  const _FeatureHighlight({
    required this.icon,
    required this.title,
    required this.subtitle,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.base),
      decoration: BoxDecoration(
        color: AppColors.primarySurface,
        borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
        border: Border.all(color: AppColors.primary.withOpacity(0.3)),
      ),
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: AppColors.primary.withOpacity(0.15),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: AppColors.primary, size: 22),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title,
                    style: AppTypography.titleSmall
                        .copyWith(color: AppColors.primary)),
                const SizedBox(height: 2),
                Text(subtitle,
                    style: AppTypography.bodySmall
                        .copyWith(color: AppColors.textTertiary, height: 1.4)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
