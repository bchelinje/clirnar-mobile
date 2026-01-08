import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../features/auth/presentation/pages/login_page.dart';
import '../../features/auth/presentation/pages/register_page.dart';
import '../../features/auth/presentation/pages/role_selection_page.dart';
import '../../features/auth/providers/auth_provider.dart';
import '../../features/client/presentation/pages/client_home_page.dart';
import '../../features/client/presentation/pages/post_job_page.dart';
import '../../features/client/presentation/pages/job_details_page.dart';
import '../../features/client/presentation/pages/client_profile_page.dart';
import '../../features/cleaner/presentation/pages/cleaner_home_page.dart';
import '../../features/cleaner/presentation/pages/available_jobs_page.dart';
import '../../features/cleaner/presentation/pages/cleaner_profile_setup_page.dart';
import '../../features/cleaner/presentation/pages/cleaner_profile_page.dart';
import '../../features/admin/presentation/pages/admin_dashboard_page.dart';
import '../../features/shared/presentation/pages/splash_page.dart';
import '../../features/shared/presentation/pages/landing_page.dart';
import '../../features/shared/presentation/pages/notifications_page.dart';
import '../../core/models/user_model.dart';

final appRouterProvider = Provider<GoRouter>((ref) {
  final authState = ref.watch(authStateProvider);

  return GoRouter(
    initialLocation: '/splash',
    redirect: (context, state) {
      final isAuthenticated = authState.value != null;
      final isOnAuthPage = state.matchedLocation.startsWith('/auth');
      final isOnSplash = state.matchedLocation == '/splash';
      final isOnLanding = state.matchedLocation == '/';

      if (isOnSplash) {
        return null;
      }

      if (isOnLanding && !isAuthenticated) {
        return null; // Allow unauthenticated users to see landing page
      }

      if (!isAuthenticated && !isOnAuthPage && !isOnLanding) {
        return '/';
      }

      if (isAuthenticated && (isOnAuthPage || isOnLanding)) {
        final user = authState.value;
        return _getHomeRouteForUser(user);
      }

      return null;
    },
    routes: [
      GoRoute(
        path: '/',
        builder: (context, state) => const LandingPage(),
      ),
      GoRoute(
        path: '/splash',
        builder: (context, state) => const SplashPage(),
      ),
      GoRoute(
        path: '/auth/login',
        builder: (context, state) => const LoginPage(),
      ),
      GoRoute(
        path: '/auth/register',
        builder: (context, state) => const RegisterPage(),
      ),
      GoRoute(
        path: '/auth/role-selection',
        builder: (context, state) => const RoleSelectionPage(),
      ),

      // Client routes
      GoRoute(
        path: '/client/home',
        builder: (context, state) => const ClientHomePage(),
      ),
      GoRoute(
        path: '/client/profile',
        builder: (context, state) => const ClientProfilePage(),
      ),
      GoRoute(
        path: '/client/post-job',
        builder: (context, state) => const PostJobPage(),
      ),
      GoRoute(
        path: '/client/job/:jobId',
        builder: (context, state) {
          final jobId = state.pathParameters['jobId']!;
          return JobDetailsPage(jobId: jobId);
        },
      ),

      // Cleaner routes
      GoRoute(
        path: '/cleaner/home',
        builder: (context, state) => const CleanerHomePage(),
      ),
      GoRoute(
        path: '/cleaner/profile',
        builder: (context, state) => const CleanerProfilePage(),
      ),
      GoRoute(
        path: '/cleaner/available-jobs',
        builder: (context, state) => const AvailableJobsPage(),
      ),
      GoRoute(
        path: '/cleaner/profile-setup',
        builder: (context, state) => const CleanerProfileSetupPage(),
      ),

      // Admin routes
      GoRoute(
        path: '/admin/dashboard',
        builder: (context, state) => const AdminDashboardPage(),
      ),

      // Shared routes
      GoRoute(
        path: '/notifications',
        builder: (context, state) => const NotificationsPage(),
      ),
    ],
  );
});

String _getHomeRouteForUser(UserModel? user) {
  if (user == null) return '/auth/login';

  switch (user.role) {
    case UserRole.client:
      return '/client/home';
    case UserRole.cleaner:
      return user.cleanerProfile?.bio.isEmpty ?? true
          ? '/cleaner/profile-setup'
          : '/cleaner/home';
    case UserRole.admin:
      return '/admin/dashboard';
  }
}
