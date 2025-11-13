import 'package:flutter/material.dart';
import 'firebase_initializer.dart';
import 'screens/login_screen.dart';
import 'screens/signup_screen.dart';
import 'screens/forgot_password_screen.dart';
import 'screens/dashboard.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  try {
    print('🚀 Initializing Firebase...');
    await FirebaseInitializer.initialize();
    print('✅ Firebase initialized successfully.');
  } catch (e, stack) {
    print('❌ Firebase initialization failed: $e');
    print(stack);
  }

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'My Personal App',
      theme: ThemeData(
        primarySwatch: Colors.teal,
        scaffoldBackgroundColor: const Color(0xFFFFFCF7),
      ),
      home: const SafeStartup(),
      routes: {
        '/signup': (context) => const SignupScreen(),
        '/forgot': (context) => const ForgotPasswordScreen(),
        '/dashboard': (context) => const DashboardScreen(),
      },
    );
  }
}

/// 🔄 Simple widget that shows loading or error if Firebase fails
class SafeStartup extends StatefulWidget {
  const SafeStartup({super.key});

  @override
  State<SafeStartup> createState() => _SafeStartupState();
}

class _SafeStartupState extends State<SafeStartup> {
  bool _initialized = false;
  bool _error = false;

  @override
  void initState() {
    super.initState();
    _initialize();
  }

  Future<void> _initialize() async {
    try {
      await FirebaseInitializer.initialize();
      setState(() => _initialized = true);
    } catch (e) {
      print('⚠️ Startup Firebase init failed: $e');
      setState(() => _error = true);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_error) {
      return const Scaffold(
        backgroundColor: Colors.red,
        body: Center(
          child: Text(
            'Firebase initialization failed 😢',
            style: TextStyle(color: Colors.white, fontSize: 18),
          ),
        ),
      );
    }

    if (!_initialized) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    return const LoginScreen();
  }
}
