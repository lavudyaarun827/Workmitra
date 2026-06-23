import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:go_router/go_router.dart';
import 'package:workmitra/core/theme/app_theme.dart';
import 'package:workmitra/core/widgets/shared_widgets.dart';

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final PageController _pageController = PageController();
  int _currentPage = 0;

  final List<_OnboardingPage> _pages = const [
    _OnboardingPage(
      icon: Icons.work_rounded,
      title: 'Find Work Fast',
      subtitle: 'Browse hundreds of construction jobs near you. Apply instantly with one tap.',
      color: AppTheme.primaryColor,
    ),
    _OnboardingPage(
      icon: Icons.people_rounded,
      title: 'Find Workers Instantly',
      subtitle: 'Post a job and connect with skilled workers in your city within minutes.',
      color: AppTheme.accentColor,
    ),
    _OnboardingPage(
      icon: Icons.verified_rounded,
      title: 'Trust & Safety',
      subtitle: 'Verified profiles, ratings, and reviews to ensure quality on every job.',
      color: AppTheme.successColor,
    ),
  ];

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(gradient: AppTheme.darkGradient),
        child: SafeArea(
          child: Column(
            children: [
              // Skip button
              Align(
                alignment: Alignment.topRight,
                child: TextButton(
                  onPressed: () => context.go('/login'),
                  child: Text(
                    'Skip',
                    style: TextStyle(color: AppTheme.textSecondary),
                  ),
                ),
              ),
              // Pages
              Expanded(
                child: PageView.builder(
                  controller: _pageController,
                  itemCount: _pages.length,
                  onPageChanged: (i) => setState(() => _currentPage = i),
                  itemBuilder: (context, index) {
                    final page = _pages[index];
                    return Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 32),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Container(
                            width: 140,
                            height: 140,
                            decoration: BoxDecoration(
                              color: page.color.withValues(alpha: 0.15),
                              shape: BoxShape.circle,
                              border: Border.all(
                                color: page.color.withValues(alpha: 0.3),
                                width: 2,
                              ),
                            ),
                            child: Icon(page.icon, size: 72, color: page.color),
                          )
                              .animate(key: ValueKey(index))
                              .scale(duration: 500.ms, curve: Curves.elasticOut)
                              .fadeIn(duration: 400.ms),
                          const SizedBox(height: 48),
                          Text(
                            page.title,
                            style: Theme.of(context).textTheme.displayMedium?.copyWith(
                                  fontWeight: FontWeight.bold,
                                  color: AppTheme.textPrimary,
                                ),
                            textAlign: TextAlign.center,
                          )
                              .animate(key: ValueKey('title_$index'))
                              .fadeIn(delay: 200.ms)
                              .slideY(begin: 0.3, end: 0),
                          const SizedBox(height: 16),
                          Text(
                            page.subtitle,
                            style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                                  color: AppTheme.textSecondary,
                                  height: 1.6,
                                ),
                            textAlign: TextAlign.center,
                          )
                              .animate(key: ValueKey('sub_$index'))
                              .fadeIn(delay: 400.ms),
                        ],
                      ),
                    );
                  },
                ),
              ),
              // Dots indicator
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: List.generate(
                  _pages.length,
                  (i) => AnimatedContainer(
                    duration: const Duration(milliseconds: 300),
                    margin: const EdgeInsets.symmetric(horizontal: 4),
                    width: _currentPage == i ? 24 : 8,
                    height: 8,
                    decoration: BoxDecoration(
                      color: _currentPage == i
                          ? AppTheme.primaryColor
                          : AppTheme.dividerDark,
                      borderRadius: BorderRadius.circular(4),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 40),
              // Buttons
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                child: Column(
                  children: [
                    if (_currentPage < _pages.length - 1)
                      GradientButton(
                        text: 'Next',
                        icon: Icons.arrow_forward_rounded,
                        onPressed: () => _pageController.nextPage(
                          duration: const Duration(milliseconds: 400),
                          curve: Curves.easeInOut,
                        ),
                      )
                    else ...[
                      GradientButton(
                        text: 'Get Started',
                        icon: Icons.rocket_launch_rounded,
                        onPressed: () => context.go('/login'),
                      ),
                      const SizedBox(height: 12),
                      OutlinedButton(
                        onPressed: () => context.go('/login'),
                        child: const Text('I Already Have an Account'),
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(height: 32),
            ],
          ),
        ),
      ),
    );
  }
}

class _OnboardingPage {
  final IconData icon;
  final String title;
  final String subtitle;
  final Color color;

  const _OnboardingPage({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.color,
  });
}
