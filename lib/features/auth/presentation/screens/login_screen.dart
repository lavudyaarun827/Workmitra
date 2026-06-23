import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:pinput/pinput.dart';
import 'package:workmitra/core/theme/app_theme.dart';
import 'package:workmitra/core/widgets/shared_widgets.dart';
import 'package:workmitra/features/auth/presentation/providers/auth_providers.dart';

class LoginScreen extends ConsumerStatefulWidget {
  const LoginScreen({super.key});

  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends ConsumerState<LoginScreen> {
  final _phoneController = TextEditingController();
  final _nameController = TextEditingController();
  final _formKey = GlobalKey<FormState>();
  bool _otpSent = false;
  String _otp = '';

  @override
  void dispose() {
    _phoneController.dispose();
    _nameController.dispose();
    super.dispose();
  }

  Future<void> _sendOtp() async {
    if (!_formKey.currentState!.validate()) return;
    await ref.read(authNotifierProvider.notifier).sendOtp(_phoneController.text.trim());
    setState(() => _otpSent = true);
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('OTP sent! Use any 6 digits for demo.'),
          backgroundColor: AppTheme.successColor,
        ),
      );
    }
  }

  Future<void> _verifyOtp() async {
    if (_otp.length != 6) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter 6-digit OTP')),
      );
      return;
    }
    final success = await ref.read(authNotifierProvider.notifier).verifyOtp(
          phone: _phoneController.text.trim(),
          otp: _otp,
          name: _nameController.text.trim().isEmpty
              ? 'User'
              : _nameController.text.trim(),
          role: '',
        );
    if (success && mounted) {
      final user = ref.read(currentUserProvider);
      if (user != null && user.role.isEmpty) {
        context.go('/role-select');
      } else if (user != null && !user.isProfileComplete) {
        context.go(user.isWorker ? '/worker-profile-setup' : '/employer-profile-setup');
      } else {
        context.go('/home');
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final authState = ref.watch(authNotifierProvider);
    final isLoading = authState.isLoading;

    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(gradient: AppTheme.darkGradient),
        child: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: 40),
                  // Logo
                  Center(
                    child: Container(
                      width: 72,
                      height: 72,
                      decoration: BoxDecoration(
                        gradient: AppTheme.primaryGradient,
                        shape: BoxShape.circle,
                        boxShadow: AppTheme.glowShadow,
                      ),
                      child: const Icon(
                        Icons.construction_rounded,
                        size: 36,
                        color: Colors.white,
                      ),
                    ),
                  ).animate().scale(duration: 500.ms, curve: Curves.elasticOut),
                  const SizedBox(height: 32),
                  Text(
                    _otpSent ? 'Verify OTP' : 'Welcome to\nWorkMitra',
                    style: Theme.of(context).textTheme.displayMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                          height: 1.2,
                        ),
                  ).animate().fadeIn(delay: 200.ms).slideX(begin: -0.2, end: 0),
                  const SizedBox(height: 8),
                  Text(
                    _otpSent
                        ? 'Enter the 6-digit code sent to ${_phoneController.text}'
                        : 'Sign in to find work or hire workers',
                    style: Theme.of(context).textTheme.bodyMedium,
                  ).animate().fadeIn(delay: 300.ms),
                  const SizedBox(height: 40),

                  if (!_otpSent) ...[
                    // Name Field
                    AppTextField(
                      label: 'Your Name',
                      hint: 'Enter your full name',
                      controller: _nameController,
                      prefixIcon: Icons.person_rounded,
                      validator: (v) {
                        if (v == null || v.isEmpty) return 'Please enter your name';
                        return null;
                      },
                    ).animate().fadeIn(delay: 400.ms).slideY(begin: 0.2, end: 0),
                    const SizedBox(height: 20),

                    // Phone Field
                    AppTextField(
                      label: 'Phone Number',
                      hint: '+91 98765 43210',
                      controller: _phoneController,
                      keyboardType: TextInputType.phone,
                      prefixIcon: Icons.phone_rounded,
                      validator: (v) {
                        if (v == null || v.isEmpty) return 'Please enter phone number';
                        if (v.length < 10) return 'Enter valid phone number';
                        return null;
                      },
                    ).animate().fadeIn(delay: 500.ms).slideY(begin: 0.2, end: 0),
                    const SizedBox(height: 32),

                    GradientButton(
                      text: 'Send OTP',
                      icon: Icons.send_rounded,
                      isLoading: isLoading,
                      onPressed: _sendOtp,
                    ).animate().fadeIn(delay: 600.ms).slideY(begin: 0.2, end: 0),
                  ] else ...[
                    // OTP Input
                    Center(
                      child: Pinput(
                        length: 6,
                        onChanged: (v) => _otp = v,
                        onCompleted: (v) {
                          _otp = v;
                          _verifyOtp();
                        },
                        defaultPinTheme: PinTheme(
                          width: 52,
                          height: 60,
                          textStyle: const TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                            color: AppTheme.textPrimary,
                          ),
                          decoration: BoxDecoration(
                            color: AppTheme.surfaceDark,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: AppTheme.dividerDark),
                          ),
                        ),
                        focusedPinTheme: PinTheme(
                          width: 52,
                          height: 60,
                          textStyle: const TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                            color: AppTheme.textPrimary,
                          ),
                          decoration: BoxDecoration(
                            color: AppTheme.surfaceDark,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                                color: AppTheme.primaryColor, width: 2),
                          ),
                        ),
                      ),
                    ).animate().fadeIn(delay: 200.ms).scale(begin: Offset(0.8, 0.8)),
                    const SizedBox(height: 32),

                    GradientButton(
                      text: 'Verify & Continue',
                      icon: Icons.check_circle_rounded,
                      isLoading: isLoading,
                      onPressed: _verifyOtp,
                    ),
                    const SizedBox(height: 16),
                    Center(
                      child: TextButton(
                        onPressed: () => setState(() => _otpSent = false),
                        child: const Text(
                          'Change Phone Number',
                          style: TextStyle(color: AppTheme.primaryColor),
                        ),
                      ),
                    ),
                  ],

                  const SizedBox(height: 40),
                  // Terms
                  Center(
                    child: Text(
                      'By continuing, you agree to our Terms of Service\nand Privacy Policy',
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            color: AppTheme.textSecondary.withValues(alpha: 0.6),
                          ),
                      textAlign: TextAlign.center,
                    ),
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
