import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:firebase_core/firebase_core.dart';
import 'firebase_options.dart';
import 'theme/app_theme.dart';
import 'providers/story_provider.dart';
import 'providers/auth_provider.dart';
import 'screens/landing_screen.dart';
import 'screens/create_story_screen.dart';
import 'screens/editor_screen.dart';
import 'screens/dashboard_screen.dart';
import 'screens/login_screen.dart';
import 'screens/signup_screen.dart';
import 'screens/pricing_screen.dart';
import 'screens/admin_dashboard_screen.dart';
import 'screens/ai_chat_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  String? firebaseInitError;
  try {
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );
  } catch (e) {
    firebaseInitError =
        'Firebase failed to initialize. Check your platform Firebase config and try again.';
    debugPrint('Firebase initialization error: $e');
  }
  runApp(StoryWriterApp(firebaseInitError: firebaseInitError));
}

class StoryWriterApp extends StatelessWidget {
  final String? firebaseInitError;

  const StoryWriterApp({
    super.key,
    this.firebaseInitError,
  });

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => StoryProvider()),
        ChangeNotifierProvider(
          create: (_) => AuthProvider(
            firebaseAvailable: firebaseInitError == null,
            firebaseInitError: firebaseInitError,
          ),
        ),
      ],
      child: MaterialApp(
        title: 'StoryAI – AI Book Writer',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.darkTheme,
        initialRoute: '/',
        onGenerateRoute: (settings) {
          final routes = <String, WidgetBuilder>{
            '/': (_) => const LandingScreen(),
            '/create': (_) => const CreateStoryScreen(),
            '/editor': (_) => const EditorScreen(),
            '/dashboard': (_) => const DashboardScreen(),
            '/login': (_) => const LoginScreen(),
            '/signup': (_) => const SignupScreen(),
            '/pricing': (_) => const PricingScreen(),
            '/admin': (_) => const AdminDashboardScreen(),
            '/chat': (_) => const AiChatScreen(),
          };

          final builder = routes[settings.name];
          if (builder == null) {
            return MaterialPageRoute(
              builder: (_) => const LandingScreen(),
              settings: settings,
            );
          }

          return PageRouteBuilder(
            settings: settings,
            pageBuilder: (context, _, __) => builder(context),
            transitionDuration: const Duration(milliseconds: 350),
            reverseTransitionDuration: const Duration(milliseconds: 250),
            transitionsBuilder:
                (context, animation, secondaryAnimation, child) {
              final fade = CurvedAnimation(
                parent: animation,
                curve: Curves.easeOut,
              );
              final slide = Tween(
                begin: const Offset(0.03, 0),
                end: Offset.zero,
              ).animate(fade);

              return FadeTransition(
                opacity: fade,
                child: SlideTransition(
                  position: slide,
                  child: child,
                ),
              );
            },
          );
        },
      ),
    );
  }
}
