import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:skin_care/screens/home_screen.dart';
import 'package:skin_care/screens/login_screen.dart';
import 'package:skin_care/screens/questionnaire_screen.dart';
import 'package:skin_care/state/app_state.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    _navigate();
  }

  Future<void> _navigate() async {
    final state = context.read<AppState>();

    // Wait for preferences AND show splash for at least 2 seconds — whichever
    // takes longer. This guarantees profileComplete is fully loaded before
    // we decide where to go.
    await Future.wait([
      state.loadPreferences(),
      Future<void>.delayed(const Duration(seconds: 2)),
    ]);

    if (!mounted) return;

    final user = FirebaseAuth.instance.currentUser;
    final isLoggedIn = user != null && !user.isAnonymous;

    if (!isLoggedIn) {
      // Not logged in → go to login
      _go(const LoginScreen());
    } else if (state.profileComplete) {
      // Returning user who already filled questionnaire → go straight home
      _go(const HomeScreen());
    } else {
      // Logged-in but first time → show questionnaire once
      _go(const QuestionnaireScreen());
    }
  }

  void _go(Widget screen) {
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (_) => screen),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.spa, size: 86, color: Theme.of(context).colorScheme.primary),
            const SizedBox(height: 16),
            Text('SKIN GUIDER', style: Theme.of(context).textTheme.headlineMedium),
            const SizedBox(height: 8),
            Text('Analyze. Protect. Glow.', style: Theme.of(context).textTheme.bodyMedium),
          ],
        ),
      ),
    );
  }
}