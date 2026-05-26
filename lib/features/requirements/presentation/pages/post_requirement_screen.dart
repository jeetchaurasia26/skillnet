import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:skillnet/core/constants/app_colors.dart';
import 'package:skillnet/core/constants/app_spacing.dart';
import 'package:skillnet/core/constants/app_typography.dart';
import 'package:skillnet/features/auth/presentation/widgets/auth_widgets.dart';

enum _UrgencyOption { flexible, withinWeek, within3Days, urgent }

extension _UrgencyExt on _UrgencyOption {
  String get label {
    switch (this) {
      case _UrgencyOption.flexible: return 'Flexible';
      case _UrgencyOption.withinWeek: return 'Within a week';
      case _UrgencyOption.within3Days: return 'Within 3 days';
      case _UrgencyOption.urgent: return '🔥 Urgent';
    }
  }
}

class PostRequirementScreen extends ConsumerStatefulWidget {
  const PostRequirementScreen({super.key});

  @override
  ConsumerState<PostRequirementScreen> createState() =>
      _PostRequirementScreenState();
}

class _PostRequirementScreenState
    extends ConsumerState<PostRequirementScreen> {
  final _formKey = GlobalKey<FormState>();
  final _titleCtrl = TextEditingController();
  final _descCtrl = TextEditingController();
  final _budgetMinCtrl = TextEditingController();
  final _budgetMaxCtrl = TextEditingController();

  String? _selectedCategory;
  _UrgencyOption _urgency = _UrgencyOption.flexible;
  bool _isRemote = false;
  bool _isLoading = false;
  int _step = 0; // 0=basics, 1=budget, 2=details

  static const _categories = [
    'Development', 'Design', 'Marketing', 'Home Services',
    'Photography', 'Writing', 'Video', 'Tutoring',
    'Legal', 'Accounting', 'Interior Design', 'Other',
  ];

  @override
  void dispose() {
    _titleCtrl.dispose();
    _descCtrl.dispose();
    _budgetMinCtrl.dispose();
    _budgetMaxCtrl.dispose();
    super.dispose();
  }

  void _nextStep() {
    if (_step == 0) {
      if (_titleCtrl.text.trim().isEmpty) {
        _showError('Please enter a title');
        return;
      }
      if (_selectedCategory == null) {
        _showError('Please select a category');
        return;
      }
    }
    setState(() => _step++);
  }

  void _prevStep() => setState(() => _step--);

  void _showError(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Text(msg),
      backgroundColor: AppColors.error,
      behavior: SnackBarBehavior.floating,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      margin: const EdgeInsets.all(16),
    ));
  }

  Future<void> _submit() async {
    if (_descCtrl.text.trim().length < 20) {
      _showError('Description must be at least 20 characters');
      return;
    }
    setState(() => _isLoading = true);
    await Future.delayed(const Duration(seconds: 2)); // Simulate API call
    if (!mounted) return;
    setState(() => _isLoading = false);
    // Show success and pop
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Row(children: [
        const Icon(Icons.check_circle_rounded, color: AppColors.primary),
        const SizedBox(width: 10),
        Text('Requirement posted!',
            style: AppTypography.labelMedium
                .copyWith(color: AppColors.textPrimary)),
      ]),
      backgroundColor: AppColors.bgElevated,
      behavior: SnackBarBehavior.floating,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      margin: const EdgeInsets.all(16),
    ));
    context.pop();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bgBase,
      appBar: AppBar(
        backgroundColor: AppColors.bgBase,
        leading: IconButton(
          icon: const Icon(Icons.close_rounded, color: AppColors.textPrimary),
          onPressed: () => context.pop(),
        ),
        title: Text('Post Requirement',
            style: AppTypography.titleMedium),
        centerTitle: true,
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(4),
          child: SrnStepIndicator(total: 3, current: _step),
        ),
      ),
      body: Form(
        key: _formKey,
        child: AnimatedSwitcher(
          duration: const Duration(milliseconds: 300),
          child: _step == 0
              ? _Step0(
                  key: const ValueKey(0),
                  titleCtrl: _titleCtrl,
                  selectedCategory: _selectedCategory,
                  categories: _categories,
                  onCategorySelected: (c) =>
                      setState(() => _selectedCategory = c),
                )
              : _step == 1
                  ? _Step1(
                      key: const ValueKey(1),
                      budgetMinCtrl: _budgetMinCtrl,
                      budgetMaxCtrl: _budgetMaxCtrl,
                      urgency: _urgency,
                      onUrgencyChanged: (u) => setState(() => _urgency = u),
                    )
                  : _Step2(
                      key: const ValueKey(2),
                      descCtrl: _descCtrl,
                      isRemote: _isRemote,
                      onRemoteToggled: (v) => setState(() => _isRemote = v),
                    ),
        ),
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(
              AppSpacing.pagePadding, 0,
              AppSpacing.pagePadding, AppSpacing.base),
          child: Row(
            children: [
              if (_step > 0) ...[
                Expanded(
                  child: OutlinedButton(
                    onPressed: _prevStep,
                    style: OutlinedButton.styleFrom(
                      side: const BorderSide(color: AppColors.borderDefault),
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(AppSpacing.radiusMd)),
                      minimumSize: const Size(0, AppSpacing.btnMd),
                    ),
                    child: Text('Back',
                        style: AppTypography.labelLarge
                            .copyWith(color: AppColors.textPrimary)),
                  ),
                ),
                const SizedBox(width: 12),
              ],
              Expanded(
                flex: 2,
                child: SrnPrimaryButton(
                  label: _step < 2 ? 'Next' : 'Post Requirement',
                  isLoading: _isLoading,
                  onPressed: _step < 2 ? _nextStep : _submit,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ── Step 0: Title + Category ──────────────────────────────────────────────────
class _Step0 extends StatelessWidget {
  final TextEditingController titleCtrl;
  final String? selectedCategory;
  final List<String> categories;
  final ValueChanged<String> onCategorySelected;

  const _Step0({
    super.key,
    required this.titleCtrl,
    required this.selectedCategory,
    required this.categories,
    required this.onCategorySelected,
  });

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(AppSpacing.pagePadding),
      children: [
        Text('What do you need?',
            style: AppTypography.headlineSmall
                .copyWith(fontWeight: FontWeight.w700))
            .animate().fadeIn().slideY(begin: 0.1, end: 0),
        const SizedBox(height: 6),
        Text('Be specific — better titles attract better providers.',
            style: AppTypography.bodyMedium
                .copyWith(color: AppColors.textTertiary))
            .animate(delay: 80.ms).fadeIn(),
        const SizedBox(height: AppSpacing.xl),

        SrnTextField(
          label: 'Requirement Title *',
          hint: 'e.g. Need Flutter developer for 3-month project',
          controller: titleCtrl,
        ).animate(delay: 100.ms).fadeIn().slideY(begin: 0.1, end: 0),

        const SizedBox(height: AppSpacing.xl),

        Text('Category *', style: AppTypography.labelMedium
            .copyWith(color: AppColors.textSecondary))
            .animate(delay: 150.ms).fadeIn(),
        const SizedBox(height: 10),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: categories.asMap().entries.map((e) {
            final selected = selectedCategory == e.value;
            return GestureDetector(
              onTap: () => onCategorySelected(e.value),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.md, vertical: AppSpacing.sm),
                decoration: BoxDecoration(
                  color: selected ? AppColors.primarySurface : AppColors.bgSurface,
                  borderRadius: BorderRadius.circular(AppSpacing.radiusFull),
                  border: Border.all(
                    color: selected ? AppColors.primary : AppColors.borderDefault,
                    width: selected ? 1.5 : 1,
                  ),
                ),
                child: Text(e.value,
                    style: AppTypography.labelMedium.copyWith(
                      color: selected ? AppColors.primary : AppColors.textSecondary,
                    )),
              ),
            ).animate(delay: Duration(milliseconds: 160 + e.key * 30))
                .fadeIn()
                .scale(begin: const Offset(0.9, 0.9), end: const Offset(1, 1));
          }).toList(),
        ),
      ],
    );
  }
}

// ── Step 1: Budget + Urgency ──────────────────────────────────────────────────
class _Step1 extends StatelessWidget {
  final TextEditingController budgetMinCtrl;
  final TextEditingController budgetMaxCtrl;
  final _UrgencyOption urgency;
  final ValueChanged<_UrgencyOption> onUrgencyChanged;

  const _Step1({
    super.key,
    required this.budgetMinCtrl,
    required this.budgetMaxCtrl,
    required this.urgency,
    required this.onUrgencyChanged,
  });

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(AppSpacing.pagePadding),
      children: [
        Text('Budget & Timeline',
            style: AppTypography.headlineSmall
                .copyWith(fontWeight: FontWeight.w700))
            .animate().fadeIn().slideY(begin: 0.1, end: 0),
        const SizedBox(height: 6),
        Text('This helps providers send you relevant bids.',
            style: AppTypography.bodyMedium
                .copyWith(color: AppColors.textTertiary))
            .animate(delay: 80.ms).fadeIn(),
        const SizedBox(height: AppSpacing.xl),

        Row(
          children: [
            Expanded(
              child: SrnTextField(
                label: 'Min Budget (₹)',
                hint: '10,000',
                controller: budgetMinCtrl,
                keyboardType: TextInputType.number,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: SrnTextField(
                label: 'Max Budget (₹)',
                hint: '50,000',
                controller: budgetMaxCtrl,
                keyboardType: TextInputType.number,
              ),
            ),
          ],
        ).animate(delay: 100.ms).fadeIn().slideY(begin: 0.1, end: 0),

        const SizedBox(height: AppSpacing.xl),

        Text('How urgent is this? *',
            style: AppTypography.labelMedium
                .copyWith(color: AppColors.textSecondary))
            .animate(delay: 150.ms).fadeIn(),
        const SizedBox(height: 10),
        ...(_UrgencyOption.values.asMap().entries.map((e) {
          final selected = urgency == e.value;
          return GestureDetector(
            onTap: () => onUrgencyChanged(e.value),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              margin: const EdgeInsets.only(bottom: 8),
              padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.base, vertical: AppSpacing.md),
              decoration: BoxDecoration(
                color: selected ? AppColors.primarySurface : AppColors.bgSurface,
                borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
                border: Border.all(
                  color: selected ? AppColors.primary : AppColors.borderDefault,
                  width: selected ? 1.5 : 1,
                ),
              ),
              child: Row(
                children: [
                  Icon(
                    selected ? Icons.radio_button_checked_rounded
                        : Icons.radio_button_unchecked_rounded,
                    color: selected ? AppColors.primary : AppColors.textTertiary,
                    size: 20,
                  ),
                  const SizedBox(width: 12),
                  Text(e.value.label,
                      style: AppTypography.bodyMedium.copyWith(
                        color: selected
                            ? AppColors.primary
                            : AppColors.textPrimary,
                      )),
                ],
              ),
            ),
          ).animate(delay: Duration(milliseconds: 160 + e.key * 40)).fadeIn();
        })),
      ],
    );
  }
}

// ── Step 2: Description + Remote ─────────────────────────────────────────────
class _Step2 extends StatelessWidget {
  final TextEditingController descCtrl;
  final bool isRemote;
  final ValueChanged<bool> onRemoteToggled;

  const _Step2({
    super.key,
    required this.descCtrl,
    required this.isRemote,
    required this.onRemoteToggled,
  });

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(AppSpacing.pagePadding),
      children: [
        Text('Tell us more',
            style: AppTypography.headlineSmall
                .copyWith(fontWeight: FontWeight.w700))
            .animate().fadeIn().slideY(begin: 0.1, end: 0),
        const SizedBox(height: 6),
        Text('Detailed descriptions get 3x more quality bids.',
            style: AppTypography.bodyMedium
                .copyWith(color: AppColors.textTertiary))
            .animate(delay: 80.ms).fadeIn(),
        const SizedBox(height: AppSpacing.xl),

        SrnTextField(
          label: 'Description *',
          hint: 'Describe your requirement in detail. Include expected deliverables, timeline expectations, and any relevant technical details...',
          controller: descCtrl,
          maxLines: 8,
          minLines: 5,
        ).animate(delay: 100.ms).fadeIn().slideY(begin: 0.1, end: 0),

        const SizedBox(height: AppSpacing.xl),

        Container(
          padding: const EdgeInsets.all(AppSpacing.base),
          decoration: BoxDecoration(
            color: AppColors.bgSurface,
            borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
            border: Border.all(color: AppColors.borderDefault),
          ),
          child: Row(
            children: [
              const Icon(Icons.public_rounded,
                  color: AppColors.textSecondary, size: 22),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Remote Work',
                        style: AppTypography.bodyMedium
                            .copyWith(color: AppColors.textPrimary)),
                    Text('Can be done from anywhere',
                        style: AppTypography.labelSmall),
                  ],
                ),
              ),
              Switch(
                value: isRemote,
                onChanged: onRemoteToggled,
                activeColor: AppColors.primary,
              ),
            ],
          ),
        ).animate(delay: 200.ms).fadeIn(),

        const SizedBox(height: AppSpacing.base),

        Container(
          padding: const EdgeInsets.all(AppSpacing.base),
          decoration: BoxDecoration(
            color: AppColors.primarySurface,
            borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
            border: Border.all(color: AppColors.primary.withValues(alpha: 0.2)),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Icon(Icons.auto_awesome_rounded,
                  color: AppColors.primary, size: 18),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  'AI will automatically tag your requirement and match it with the best providers.',
                  style: AppTypography.labelSmall
                      .copyWith(color: AppColors.primary, height: 1.5),
                ),
              ),
            ],
          ),
        ).animate(delay: 250.ms).fadeIn(),
      ],
    );
  }
}
