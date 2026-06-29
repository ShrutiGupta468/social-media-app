import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:firebase_core/firebase_core.dart';
import 'config/app_config.dart';
import 'config/app_theme.dart';
import 'config/app_router.dart';
import 'core/providers/theme_provider.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Conditionally initialize Firebase based on global config
  if (AppConfig.useFirebase) {
    try {
      await Firebase.initializeApp();
      debugPrint("Firebase services initialized successfully.");
    } catch (e) {
      debugPrint("Firebase initialization failed: $e");
      debugPrint("Falling back to local simulation mode.");
    }
  } else {
    debugPrint("Running in Local Mock Simulation mode. Firebase disabled.");
  }

  runApp(
    const ProviderScope(
      child: VibeNetApp(),
    ),
  );
}

class VibeNetApp extends ConsumerWidget {
  const VibeNetApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final themeMode = ref.watch(themeModeProvider);

    return MaterialApp.router(
      title: 'VibeNet',
      debugShowCheckedModeBanner: false,
      
      // Theme parameters
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,
      themeMode: themeMode,

      // Router parameters
      routerConfig: AppRouter.router,
    );
  }
}
