import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:skin_care/screens/home_screen.dart';
import 'package:skin_care/screens/questionnaire_screen.dart';
import 'package:skin_care/screens/signup_screen.dart';
import 'package:skin_care/state/app_state.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _email = TextEditingController();
  final _pass  = TextEditingController();
  bool _loading         = false;
  bool _obscurePassword = true;

  // ── Email / Password Login ──────────────────────────────────────────────────
  Future<void> _login() async {
    if (_email.text.trim().isEmpty || _pass.text.trim().isEmpty) {
      _showSnack('Please enter email and password');
      return;
    }
    setState(() => _loading = true);
    try {
      await FirebaseAuth.instance.signInWithEmailAndPassword(
        email:    _email.text.trim(),
        password: _pass.text.trim(),
      );
      if (!mounted) return;

      final appState = context.read<AppState>();

      // ── Wait for preferences to load so profileComplete is accurate ──────
      await appState.loadPreferences();
      if (!mounted) return;

      appState.setAuthenticated(true);

      // ── Navigate based on whether profile was already completed ──────────
      // Returning user → Home, First time → Questionnaire
      _goNext(appState.profileComplete);

    } on FirebaseAuthException catch (e) {
      if (!mounted) return;
      _showSnack(_authError(e.code));
    } catch (e) {
      if (!mounted) return;
      _showSnack('Login failed. Please try again.');
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  // ── Anonymous / Guest Login ─────────────────────────────────────────────────
  Future<void> _continueAsGuest() async {
    setState(() => _loading = true);
    try {
      await FirebaseAuth.instance.signInAnonymously();
      if (!mounted) return;

      context.read<AppState>().setAuthenticated(true);

      // Guests always go to questionnaire (no persistent profile)
      _goNext(false);

    } on FirebaseAuthException catch (e) {
      if (!mounted) return;
      _showSnack('Guest login failed: ${e.message}');
    } catch (e) {
      if (!mounted) return;
      _showSnack('Guest login failed. Please try again.');
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  // ── Navigate: home if profile done, questionnaire if first time ────────────
  void _goNext(bool profileComplete) {
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (_) =>
        profileComplete ? const HomeScreen() : const QuestionnaireScreen(),
      ),
    );
  }

  void _showSnack(String msg) {
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(msg)));
  }

  String _authError(String code) {
    switch (code) {
      case 'user-not-found':
        return 'No account found with this email';
      case 'wrong-password':
        return 'Incorrect password';
      case 'invalid-email':
        return 'Invalid email address';
      case 'user-disabled':
        return 'This account has been disabled';
      case 'too-many-requests':
        return 'Too many attempts. Please try again later';
      default:
        return 'Invalid email or password';
    }
  }

  @override
  void dispose() {
    _email.dispose();
    _pass.dispose();
    super.dispose();
  }

  // ── Build ───────────────────────────────────────────────────────────────────
  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(title: const Text('Login'), centerTitle: true),
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            return Center(
              child: ConstrainedBox(
                constraints: BoxConstraints(
                  maxWidth:  450,
                  maxHeight: constraints.maxHeight * 0.92,
                ),
                child: SingleChildScrollView(
                  padding: const EdgeInsets.symmetric(horizontal: 24),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const SizedBox(height: 32),

                      // ── Logo / Header ───────────────────────────────────────
                      Container(
                        width: 72, height: 72,
                        decoration: BoxDecoration(
                          color: cs.primaryContainer,
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Icon(Icons.health_and_safety,
                            size: 40, color: cs.onPrimaryContainer),
                      ),
                      const SizedBox(height: 12),
                      Text('Welcome Back',
                          style: tt.titleLarge?.copyWith(
                              fontWeight: FontWeight.w800)),
                      const SizedBox(height: 4),
                      Text('Sign in to continue',
                          style: tt.bodySmall?.copyWith(
                              color: cs.onSurfaceVariant)),
                      const SizedBox(height: 28),

                      // ── Email Field ─────────────────────────────────────────
                      TextField(
                        controller: _email,
                        keyboardType: TextInputType.emailAddress,
                        textInputAction: TextInputAction.next,
                        decoration: const InputDecoration(
                          labelText: 'Email',
                          prefixIcon: Icon(Icons.email_outlined),
                          isDense: true,
                        ),
                      ),
                      const SizedBox(height: 14),

                      // ── Password Field ──────────────────────────────────────
                      TextField(
                        controller: _pass,
                        obscureText: _obscurePassword,
                        textInputAction: TextInputAction.done,
                        onSubmitted: (_) => _login(),
                        decoration: InputDecoration(
                          labelText: 'Password',
                          prefixIcon: const Icon(Icons.lock_outline),
                          isDense: true,
                          suffixIcon: IconButton(
                            icon: Icon(
                              _obscurePassword
                                  ? Icons.visibility_off
                                  : Icons.visibility,
                              size: 20,
                            ),
                            onPressed: () => setState(
                                    () => _obscurePassword = !_obscurePassword),
                          ),
                        ),
                      ),
                      const SizedBox(height: 24),

                      // ── Login Button ────────────────────────────────────────
                      FilledButton(
                        onPressed: _loading ? null : _login,
                        style: FilledButton.styleFrom(
                            minimumSize: const Size(double.infinity, 48)),
                        child: _loading
                            ? const SizedBox(
                            height: 20, width: 20,
                            child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: Colors.white))
                            : const Text('Login',
                            style: TextStyle(fontWeight: FontWeight.w700)),
                      ),
                      const SizedBox(height: 12),

                      // ── Continue as Guest ───────────────────────────────────
                      OutlinedButton.icon(
                        onPressed: _loading ? null : _continueAsGuest,
                        style: OutlinedButton.styleFrom(
                          minimumSize: const Size(double.infinity, 48),
                          side: BorderSide(color: cs.outline),
                        ),
                        icon: const Icon(Icons.person_outline_rounded, size: 20),
                        label: const Text('Continue as Guest',
                            style: TextStyle(fontWeight: FontWeight.w600)),
                      ),
                      const SizedBox(height: 8),

                      // ── Guest note ──────────────────────────────────────────
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 12, vertical: 8),
                        decoration: BoxDecoration(
                          color: cs.surfaceContainerLow,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Row(children: [
                          Icon(Icons.info_outline_rounded,
                              size: 14, color: cs.onSurfaceVariant),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              'Guest history is saved locally. '
                                  'Sign up anytime to sync across devices.',
                              style: tt.labelSmall?.copyWith(
                                  color: cs.onSurfaceVariant, height: 1.4),
                            ),
                          ),
                        ]),
                      ),
                      const SizedBox(height: 20),

                      // ── Sign Up link ────────────────────────────────────────
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text("Don't have an account? ",
                              style: tt.bodySmall),
                          TextButton(
                            onPressed: () => Navigator.push(
                              context,
                              MaterialPageRoute(
                                  builder: (_) => const SignupScreen()),
                            ),
                            style: TextButton.styleFrom(
                              padding: EdgeInsets.zero,
                              minimumSize: Size.zero,
                              tapTargetSize:
                              MaterialTapTargetSize.shrinkWrap,
                            ),
                            child: const Text('Sign Up',
                                style: TextStyle(
                                    fontWeight: FontWeight.bold)),
                          ),
                        ],
                      ),
                      const SizedBox(height: 24),
                    ],
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}