import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:workmitra/core/theme/app_theme.dart';
import 'package:workmitra/core/widgets/shared_widgets.dart';
import 'package:workmitra/features/auth/presentation/providers/auth_providers.dart';

class RoleSelectScreen extends ConsumerWidget {
  const RoleSelectScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final authState = ref.watch(authNotifierProvider);
    final isLoading = authState.isLoading;

    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(gradient: AppTheme.darkGradient),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 40),
                Text(
                  'I am a...',
                  style: Theme.of(context).textTheme.displayMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                ).animate().fadeIn(delay: 100.ms).slideX(begin: -0.2, end: 0),
                const SizedBox(height: 8),
                Text(
                  'Choose your role to get started on WorkMitra',
                  style: Theme.of(context).textTheme.bodyMedium,
                ).animate().fadeIn(delay: 200.ms),
                const SizedBox(height: 48),

                // Worker Card
                _RoleCard(
                  icon: Icons.engineering_rounded,
                  title: 'Worker',
                  subtitle: 'I am looking for construction work and daily wage jobs',
                  gradient: AppTheme.primaryGradient,
                  delay: 300,
                  onTap: isLoading
                      ? null
                      : () async {
                          await ref
                              .read(authNotifierProvider.notifier)
                              .updateRole('worker');
                          if (context.mounted) {
                            context.go('/worker-profile-setup');
                          }
                        },
                ),
                const SizedBox(height: 20),

                // Employer Card
                _RoleCard(
                  icon: Icons.business_center_rounded,
                  title: 'Employer',
                  subtitle: 'I am a contractor or homeowner looking to hire workers',
                  gradient: AppTheme.accentGradient,
                  delay: 450,
                  onTap: isLoading
                      ? null
                      : () async {
                          await ref
                              .read(authNotifierProvider.notifier)
                              .updateRole('employer');
                          if (context.mounted) {
                            context.go('/employer-profile-setup');
                          }
                        },
                ),

                if (isLoading) ...[
                  const SizedBox(height: 32),
                  const Center(
                    child: CircularProgressIndicator(color: AppTheme.primaryColor),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _RoleCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final LinearGradient gradient;
  final int delay;
  final VoidCallback? onTap;

  const _RoleCard({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.gradient,
    required this.delay,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          gradient: gradient,
          borderRadius: BorderRadius.circular(AppTheme.radiusXLarge),
          boxShadow: AppTheme.glowShadow,
        ),
        child: Row(
          children: [
            Container(
              width: 72,
              height: 72,
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.2),
                shape: BoxShape.circle,
              ),
              child: Icon(icon, size: 36, color: Colors.white),
            ),
            const SizedBox(width: 20),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    subtitle,
                    style: TextStyle(
                      fontSize: 13,
                      color: Colors.white.withValues(alpha: 0.85),
                      height: 1.4,
                    ),
                  ),
                ],
              ),
            ),
            const Icon(Icons.arrow_forward_ios_rounded,
                color: Colors.white, size: 20),
          ],
        ),
      ),
    )
        .animate()
        .fadeIn(delay: Duration(milliseconds: delay))
        .slideY(begin: 0.3, end: 0, curve: Curves.easeOut);
  }
}
