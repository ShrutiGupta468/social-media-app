import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../features/auth/presentation/screens/splash_screen.dart';
import '../features/auth/presentation/screens/onboarding_screen.dart';
import '../features/auth/presentation/screens/login_screen.dart';
import '../features/auth/presentation/screens/register_screen.dart';
import '../features/auth/presentation/screens/forgot_password_screen.dart';
import '../features/auth/presentation/screens/phone_login_screen.dart';
import '../features/main/presentation/screens/shell_layout.dart';
import '../features/post/presentation/screens/feed_screen.dart';
import '../features/post/presentation/screens/story_viewer_screen.dart';
import '../features/search/presentation/screens/explore_screen.dart';
import '../features/post_create/presentation/screens/create_post_screen.dart';
import '../features/reels/presentation/screens/reels_screen.dart';
import '../features/profile/presentation/screens/profile_screen.dart';
import '../features/profile/presentation/screens/edit_profile_screen.dart';
import '../features/profile/presentation/screens/privacy_settings_screen.dart';
import '../features/chat/presentation/screens/chat_list_screen.dart';
import '../features/chat/presentation/screens/chat_screen.dart';
import '../features/admin/presentation/screens/admin_dashboard_screen.dart';
import '../features/activity/presentation/screens/activity_screen.dart';

class AppRouter {
  static final parentNavigatorKey = GlobalKey<NavigatorState>();
  static final shellNavigatorKey = GlobalKey<NavigatorState>();

  static final GoRouter router = GoRouter(
    navigatorKey: parentNavigatorKey,
    initialLocation: '/splash',
    routes: [
      GoRoute(
        path: '/splash',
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
        path: '/register',
        builder: (context, state) => const RegisterScreen(),
      ),
      GoRoute(
        path: '/forgot-password',
        builder: (context, state) => const ForgotPasswordScreen(),
      ),
      GoRoute(
        path: '/phone-login',
        builder: (context, state) => const PhoneLoginScreen(),
      ),
      // Main shell layout route
      ShellRoute(
        navigatorKey: shellNavigatorKey,
        builder: (context, state, child) => ShellLayout(child: child),
        routes: [
          GoRoute(
            path: '/feed',
            pageBuilder: (context, state) => const NoTransitionPage(child: FeedScreen()),
          ),
          GoRoute(
            path: '/explore',
            pageBuilder: (context, state) => const NoTransitionPage(child: ExploreScreen()),
          ),
          GoRoute(
            path: '/create-post',
            pageBuilder: (context, state) => const NoTransitionPage(child: CreatePostScreen()),
          ),
          GoRoute(
            path: '/reels',
            pageBuilder: (context, state) => const NoTransitionPage(child: ReelsScreen()),
          ),
          GoRoute(
            path: '/profile',
            pageBuilder: (context, state) => const NoTransitionPage(child: ProfileScreen()),
          ),
        ],
      ),
      // External profile navigation
      GoRoute(
        path: '/profile/:userId',
        parentNavigatorKey: parentNavigatorKey,
        builder: (context, state) {
          final userId = state.pathParameters['userId'] ?? '';
          return ProfileScreen(userId: userId);
        },
      ),
      // Profile Editing
      GoRoute(
        path: '/edit-profile',
        parentNavigatorKey: parentNavigatorKey,
        builder: (context, state) => const EditProfileScreen(),
      ),
      GoRoute(
        path: '/privacy-settings',
        parentNavigatorKey: parentNavigatorKey,
        builder: (context, state) => const PrivacySettingsScreen(),
      ),
      // Messages and Chats
      GoRoute(
        path: '/chat-list',
        parentNavigatorKey: parentNavigatorKey,
        builder: (context, state) => const ChatListScreen(),
      ),
      GoRoute(
        path: '/chat/:channelId',
        parentNavigatorKey: parentNavigatorKey,
        builder: (context, state) {
          final channelId = state.pathParameters['channelId'] ?? '';
          final chatName = state.uri.queryParameters['name'] ?? 'Chat';
          final isGroup = state.uri.queryParameters['isGroup'] == 'true';
          return ChatScreen(channelId: channelId, chatName: chatName, isGroup: isGroup);
        },
      ),
      // Story viewer route
      GoRoute(
        path: '/story-view',
        parentNavigatorKey: parentNavigatorKey,
        builder: (context, state) {
          final extra = state.extra as Map<String, dynamic>? ?? {};
          final stories = extra['stories'] as List<dynamic>? ?? [];
          final initialIndex = extra['initialIndex'] as int? ?? 0;
          return StoryViewerScreen(stories: stories, initialIndex: initialIndex);
        },
      ),
      // Administrative dashboard
      GoRoute(
        path: '/admin',
        parentNavigatorKey: parentNavigatorKey,
        builder: (context, state) => const AdminDashboardScreen(),
      ),
      // Activity / Notifications center
      GoRoute(
        path: '/activity',
        parentNavigatorKey: parentNavigatorKey,
        builder: (context, state) => const ActivityScreen(),
      ),
    ],
  );
}
