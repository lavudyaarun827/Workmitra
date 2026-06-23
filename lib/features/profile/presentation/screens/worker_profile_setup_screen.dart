import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:workmitra/core/constants/app_constants.dart';
import 'package:workmitra/core/theme/app_theme.dart';
import 'package:workmitra/core/widgets/shared_widgets.dart';
import 'package:workmitra/features/auth/presentation/providers/auth_providers.dart';
import 'package:workmitra/features/profile/domain/profile_models.dart';
import 'package:workmitra/features/profile/presentation/providers/profile_providers.dart';

class WorkerProfileSetupScreen extends ConsumerStatefulWidget {
  const WorkerProfileSetupScreen({super.key});

  @override
  ConsumerState<WorkerProfileSetupScreen> createState() =>
      _WorkerProfileSetupScreenState();
}

class _WorkerProfileSetupScreenState
    extends ConsumerState<WorkerProfileSetupScreen> {
  final _formKey = GlobalKey<FormState>();
  final _bioController = TextEditingController();
  final _wageController = TextEditingController();
  final _expController = TextEditingController();

  final List<String> _selectedSkills = [];
  String _selectedCity = '';

  @override
  void dispose() {
    _bioController.dispose();
    _wageController.dispose();
    _expController.dispose();
    super.dispose();
  }

  Future<void> _saveProfile() async {
    if (!_formKey.currentState!.validate()) return;
    if (_selectedSkills.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please select at least one skill')),
      );
      return;
    }
    if (_selectedCity.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please select your city')),
      );
      return;
    }

    final uid = ref.read(currentUserProvider)!.uid;
    final profile = WorkerProfile(
      uid: uid,
      skills: _selectedSkills,
      experienceYears: int.tryParse(_expController.text) ?? 0,
      dailyWage: double.tryParse(_wageController.text) ?? 0,
      isOnline: false,
      city: _selectedCity,
      rating: 0.0,
      totalJobsCompleted: 0,
      bio: _bioController.text.trim(),
      verificationStatus: 'pending',
    );

    await ref.read(workerProfileProvider.notifier).saveProfile(profile);
    if (mounted) context.go('/home');
  }

  @override
  Widget build(BuildContext context) {
    final profileState = ref.watch(workerProfileProvider);
    final isLoading = profileState.isLoading;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Setup Worker Profile'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded),
          onPressed: () => context.pop(),
        ),
      ),
      body: Form(
        key: _formKey,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  gradient: AppTheme.primaryGradient,
                  borderRadius: BorderRadius.circular(AppTheme.radiusLarge),
                  boxShadow: AppTheme.glowShadow,
                ),
                child: Row(
                  children: [
                    const Icon(Icons.engineering_rounded,
                        size: 48, color: Colors.white),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Worker Profile',
                            style: TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                            ),
                          ),
                          Text(
                            'Fill in your details to start getting jobs',
                            style: TextStyle(
                              color: Colors.white.withValues(alpha: 0.85),
                              fontSize: 13,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ).animate().fadeIn(duration: 400.ms).slideY(begin: -0.2, end: 0),

              const SizedBox(height: 28),

              // Bio
              AppTextField(
                label: 'About You',
                hint: 'Describe your experience and expertise...',
                controller: _bioController,
                prefixIcon: Icons.info_outline_rounded,
                maxLines: 3,
              ).animate().fadeIn(delay: 100.ms),
              const SizedBox(height: 20),

              // Experience
              AppTextField(
                label: 'Years of Experience',
                hint: 'e.g. 5',
                controller: _expController,
                keyboardType: TextInputType.number,
                prefixIcon: Icons.workspace_premium_rounded,
                validator: (v) {
                  if (v == null || v.isEmpty) return 'Enter experience years';
                  return null;
                },
              ).animate().fadeIn(delay: 150.ms),
              const SizedBox(height: 20),

              // Daily Wage
              AppTextField(
                label: 'Expected Daily Wage (₹)',
                hint: 'e.g. 700',
                controller: _wageController,
                keyboardType: TextInputType.number,
                prefixIcon: Icons.currency_rupee_rounded,
                validator: (v) {
                  if (v == null || v.isEmpty) return 'Enter expected wage';
                  return null;
                },
              ).animate().fadeIn(delay: 200.ms),
              const SizedBox(height: 20),

              // City dropdown
              Text(
                'City',
                style: Theme.of(context).textTheme.labelLarge?.copyWith(
                      color: AppTheme.textSecondary,
                    ),
              ),
              const SizedBox(height: 8),
              Container(
                decoration: BoxDecoration(
                  color: AppTheme.surfaceDark,
                  borderRadius: BorderRadius.circular(AppTheme.radiusMedium),
                  border: Border.all(color: AppTheme.dividerDark),
                ),
                child: DropdownButtonFormField<String>(
                  value: _selectedCity.isEmpty ? null : _selectedCity,
                  hint: const Text('Select your city'),
                  dropdownColor: AppTheme.cardDark,
                  decoration: const InputDecoration(
                    border: InputBorder.none,
                    contentPadding:
                        EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                  ),
                  items: AppConstants.cities
                      .map((c) => DropdownMenuItem(value: c, child: Text(c)))
                      .toList(),
                  onChanged: (v) => setState(() => _selectedCity = v ?? ''),
                ),
              ).animate().fadeIn(delay: 250.ms),
              const SizedBox(height: 24),

              // Skills
              Text(
                'Your Skills',
                style: Theme.of(context).textTheme.labelLarge?.copyWith(
                      color: AppTheme.textSecondary,
                    ),
              ),
              const SizedBox(height: 12),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: AppConstants.skills
                    .map(
                      (skill) => FilterChip(
                        label: Text(skill),
                        selected: _selectedSkills.contains(skill),
                        onSelected: (selected) {
                          setState(() {
                            if (selected) {
                              _selectedSkills.add(skill);
                            } else {
                              _selectedSkills.remove(skill);
                            }
                          });
                        },
                        selectedColor: AppTheme.primaryColor.withValues(alpha: 0.2),
                        checkmarkColor: AppTheme.primaryColor,
                        labelStyle: TextStyle(
                          color: _selectedSkills.contains(skill)
                              ? AppTheme.primaryColor
                              : AppTheme.textSecondary,
                          fontWeight: _selectedSkills.contains(skill)
                              ? FontWeight.w600
                              : FontWeight.normal,
                        ),
                        side: BorderSide(
                          color: _selectedSkills.contains(skill)
                              ? AppTheme.primaryColor
                              : AppTheme.dividerDark,
                        ),
                      ),
                    )
                    .toList(),
              ).animate().fadeIn(delay: 300.ms),

              const SizedBox(height: 32),
              GradientButton(
                text: 'Save Profile & Continue',
                icon: Icons.check_rounded,
                isLoading: isLoading,
                onPressed: _saveProfile,
              ).animate().fadeIn(delay: 400.ms),
              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }
}
