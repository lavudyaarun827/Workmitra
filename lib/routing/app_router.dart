import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:workmitra/features/applications/presentation/screens/view_applicants_screen.dart';
import 'package:workmitra/features/auth/presentation/providers/auth_providers.dart';
import 'package:workmitra/features/auth/presentation/screens/login_screen.dart';
import 'package:workmitra/features/auth/presentation/screens/role_select_screen.dart';
import 'package:workmitra/features/home/presentation/screens/home_screen.dart';
import 'package:workmitra/features/jobs/presentation/screens/job_detail_screen.dart';
import 'package:workmitra/features/jobs/presentation/screens/job_feed_screen.dart';
import 'package:workmitra/features/jobs/presentation/screens/post_job_screen.dart';
import 'package:workmitra/features/onboarding/presentation/screens/onboarding_screen.dart';
import 'package:workmitra/features/onboarding/presentation/screens/splash_screen.dart';
import 'package:workmitra/features/profile/presentation/screens/employer_profile_setup_screen.dart';
import 'package:workmitra/features/profile/presentation/screens/worker_profile_setup_screen.dart';
import 'package:workmitra/features/ratings/presentation/screens/rate_worker_screen.dart';

final routerProvider = Provider<GoRouter>((ref) {
  final authState = ref.watch(currentUserProvider);

  return GoRouter(
    initialLocation: '/',
    redirect: (context, state) {
      final isLoggingIn = state.uri.path == '/login';
      final isSplash = state.uri.path == '/';
      final isOnboarding = state.uri.path == '/onboarding';

      if (isSplash || isOnboarding) return null;

      if (authState == null && !isLoggingIn) {
        return '/login';
      }

      if (authState != null) {
        if (isLoggingIn || isSplash || isOnboarding) {
          if (authState.role.isEmpty) {
            return '/role-select';
          }
          if (!authState.isProfileComplete) {
            return authState.isWorker
                ? '/worker-profile-setup'
                : '/employer-profile-setup';
          }
          return '/home';
        }
      }

      return null;
    },
    routes: [
      GoRoute(
        path: '/',
        builder: (context, state) => const SplashScreen(),
      ),
      GoRoute(
        path: '/onboarding',
        builder: (context, state) => const OnboardingScreen(),
      ),
      GoRoute(
        path: '/login',
        builder: (context, state) => const LoginScreen(),
      ),
      GoRoute(
        path: '/role-select',
        builder: (context, state) => const RoleSelectScreen(),
      ),
      GoRoute(
        path: '/worker-profile-setup',
        builder: (context, state) => const WorkerProfileSetupScreen(),
      ),
      GoRoute(
        path: '/employer-profile-setup',
        builder: (context, state) => const EmployerProfileSetupScreen(),
      ),
      GoRoute(
        path: '/home',
        builder: (context, state) {
          final user = ref.read(currentUserProvider);
          if (user?.isWorker == true) {
            return const WorkerHomeScreen();
          }
          return const EmployerHomeScreen();
        },
      ),
      GoRoute(
        path: '/post-job',
        builder: (context, state) => const PostJobScreen(),
      ),
      GoRoute(
        path: '/job-feed',
        builder: (context, state) => const JobFeedScreen(),
      ),
      GoRoute(
        path: '/job-detail/:id',
        builder: (context, state) {
          final jobId = state.pathParameters['id']!;
          return JobDetailScreen(jobId: jobId);
        },
      ),
      GoRoute(
        path: '/applicants/:jobId',
        builder: (context, state) {
          final jobId = state.pathParameters['jobId']!;
          return ViewApplicantsScreen(jobId: jobId);
        },
      ),
      GoRoute(
        path: '/rate/:jobId/:revieweeId/:applicationId',
        builder: (context, state) {
          final jobId = state.pathParameters['jobId']!;
          final revieweeId = state.pathParameters['revieweeId']!;
          final applicationId = state.pathParameters['applicationId']!;
          return RateWorkerScreen(
            jobId: jobId,
            revieweeId: revieweeId,
            applicationId: applicationId,
          );
        },
      ),
    ],
  );
});
