import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../screens/onboarding/splash_screen.dart';
import '../screens/onboarding/welcome_screen.dart';
import '../screens/onboarding/privy_login_screen.dart';
import '../screens/home/home_screen.dart';
import '../screens/index_detail/index_detail_screen.dart';
import '../screens/create_index/create_index_screen.dart';
import '../screens/dashboard/creator_dashboard_screen.dart';
import '../screens/profile/profile_screen.dart';
import '../screens/investments/investments_screen.dart';

class AppRouter {
  static final GoRouter router = GoRouter(
    initialLocation: '/',
    routes: [
      GoRoute(
        path: '/',
        name: 'splash',
        builder: (context, state) => const SplashScreen(),
      ),
      GoRoute(
        path: '/welcome',
        name: 'welcome',
        builder: (context, state) => const WelcomeScreen(),
      ),
      GoRoute(
        path: '/auth',
        name: 'auth',
        builder: (context, state) => const PrivyLoginScreen(),
      ),
      GoRoute(
        path: '/home',
        name: 'home',
        builder: (context, state) => const HomeScreen(),
      ),
      GoRoute(
        path: '/index-detail/:id',
        name: 'index-detail',
        builder: (context, state) {
          final indexId = state.pathParameters['id'] ?? '';
          return IndexDetailScreen(indexId: indexId);
        },
      ),
      GoRoute(
        path: '/create-index',
        name: 'create-index',
        builder: (context, state) => const CreateIndexScreen(),
      ),
      GoRoute(
        path: '/dashboard',
        name: 'dashboard',
        builder: (context, state) => const CreatorDashboardScreen(),
      ),
      GoRoute(
        path: '/portfolio',
        name: 'portfolio',
        builder: (context, state) => const ProfileScreen(),
      ),
      GoRoute(
        path: '/investments',
        name: 'investments',
        builder: (context, state) => const InvestmentsScreen(),
      ),
    ],
    errorBuilder: (context, state) => Scaffold(
      body: Center(
        child: Text('Page not found: ${state.uri}'),
      ),
    ),
  );
}
