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

class EmployerProfileSetupScreen extends ConsumerStatefulWidget {
  const EmployerProfileSetupScreen({super.key});

  @override
  ConsumerState<EmployerProfileSetupScreen> createState() =>
      _EmployerProfileSetupScreenState();
}

class _EmployerProfileSetupScreenState
    extends ConsumerState<EmployerProfileSetupScreen> {
  final _formKey = GlobalKey<FormState>();
  final _companyController = TextEditingController();
  final _bioController = TextEditingController();
  String _selectedCity = '';

  @override
  void dispose() {
    _companyController.dispose();
    _bioController.dispose();
    super.dispose();
  }

  Future<void> _saveProfile() async {
    if (!_formKey.currentState!.validate()) return;
    if (_selectedCity.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please select your city')),
      );
      return;
    }

    final uid = ref.read(currentUserProvider)!.uid;
    final profile = EmployerProfile(
      uid: uid,
      companyName: _companyController.text.trim(),
      city: _selectedCity,
      totalJobsPosted: 0,
      rating: 0.0,
      bio: _bioController.text.trim(),
    );

    await ref.read(employerProfileProvider.notifier).saveProfile(profile);
    if (mounted) context.go('/home');
  }

  @override
  Widget build(BuildContext context) {
    final profileState = ref.watch(employerProfileProvider);
    final isLoading = profileState.isLoading;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Setup Employer Profile'),
      ),
      body: Form(
        key: _formKey,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  gradient: AppTheme.accentGradient,
                  borderRadius: BorderRadius.circular(AppTheme.radiusLarge),
                  boxShadow: AppTheme.glowShadow,
                ),
                child: Row(
                  children: [
                    const Icon(Icons.business_center_rounded,
                        size: 48, color: Colors.white),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Employer Profile',
                            style: TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                            ),
                          ),
                          Text(
                            'Set up your profile to post jobs',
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
              ).animate().fadeIn(duration: 400.ms),

              const SizedBox(height: 28),

              AppTextField(
                label: 'Company / Business Name (Optional)',
                hint: 'e.g. Sharma Constructions',
                controller: _companyController,
                prefixIcon: Icons.business_rounded,
              ).animate().fadeIn(delay: 100.ms),
              const SizedBox(height: 20),

              AppTextField(
                label: 'About You / Business',
                hint: 'Describe what kind of projects you handle...',
                controller: _bioController,
                prefixIcon: Icons.info_outline_rounded,
                maxLines: 3,
              ).animate().fadeIn(delay: 150.ms),
              const SizedBox(height: 20),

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
              ).animate().fadeIn(delay: 200.ms),

              const SizedBox(height: 32),
              GradientButton(
                text: 'Save Profile & Continue',
                icon: Icons.check_rounded,
                isLoading: isLoading,
                onPressed: _saveProfile,
              ).animate().fadeIn(delay: 300.ms),
              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }
}
