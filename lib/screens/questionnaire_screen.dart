import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:skin_care/screens/home_screen.dart';
import 'package:skin_care/state/app_state.dart';

class QuestionnaireScreen extends StatefulWidget {
  const QuestionnaireScreen({super.key});

  @override
  State<QuestionnaireScreen> createState() => _QuestionnaireScreenState();
}

class _QuestionnaireScreenState extends State<QuestionnaireScreen> {
  final _name    = TextEditingController();
  final _formKey = GlobalKey<FormState>();
  String _skinType = 'Combination';
  bool   _isGuest  = false; // true for anonymous / not logged-in users

  final List<Map<String, dynamic>> _skinTypes = [
    {'name': 'Dry',         'icon': Icons.water_drop_outlined},
    {'name': 'Oily',        'icon': Icons.light_mode_outlined},
    {'name': 'Combination', 'icon': Icons.opacity},
    {'name': 'Sensitive',   'icon': Icons.healing_outlined},
    {'name': 'Normal',      'icon': Icons.face_outlined},
  ];

  @override
  void initState() {
    super.initState();

    final user = FirebaseAuth.instance.currentUser;

    // A user is treated as a guest if they have no Firebase account
    // or they signed in anonymously
    _isGuest = user == null || user.isAnonymous;

    if (!_isGuest && user != null) {
      // ── Auto-fill name from Firebase auth ──────────────────────────────
      // Priority 1: displayName (set by Google / Apple sign-in)
      if (user.displayName != null && user.displayName!.trim().isNotEmpty) {
        _name.text = user.displayName!.trim();
      }
      // Priority 2: derive a readable name from the email prefix
      else if (user.email != null && user.email!.isNotEmpty) {
        final prefix = user.email!.split('@').first;
        _name.text = prefix
            .replaceAll('.', ' ')
            .replaceAll('_', ' ')
            .split(' ')
            .map((w) =>
        w.isEmpty ? '' : '${w[0].toUpperCase()}${w.substring(1)}')
            .join(' ');
      }
    }
  }

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme       = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Skin Assessment'),
        centerTitle: true,
        // No back button — this is a one-time setup screen
        automaticallyImplyLeading: false,
      ),
      body: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Form(
              key: _formKey,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
              // ── Hero icon ─────────────────────────────────────────────
              Center(
              child: Icon(
              Icons.science_outlined,
                size: 86,
                color: colorScheme.primary,
              ),
            ),
            const SizedBox(height: 10),
            Center(
              child: Text(
                'Lets know your skin',
              style: theme.textTheme.headlineMedium?.copyWith(
              fontWeight: FontWeight.bold,
              ),
            ),
          ),
          const SizedBox(height: 5),
          Center(
            child: Text(
              'Personalize your experience',
              style: theme.textTheme.bodyMedium,
            ),
          ),
          const SizedBox(height: 20),

          // ── Name field: only shown for guest users ────────────────
          // Registered users have their name extracted from Firebase auth
          if (_isGuest) ...[
      TextFormField(
      controller: _name,
      decoration: const InputDecoration(
        labelText: 'Your name',
        prefixIcon: Icon(Icons.person_outline_rounded),
      ),
      validator: (value) {
        if (value == null || value.trim().isEmpty) {
          return 'Please enter your name';
        }
        return null;
      },
    ),
    const SizedBox(height: 16),
    ] else ...[
    // Show a read-only greeting so the user knows we picked up
    // their name — no editing required
    Container(
    padding: const EdgeInsets.symmetric(
    horizontal: 16, vertical: 14),
    decoration: BoxDecoration(
    color: colorScheme.surfaceContainerLow,
    borderRadius: BorderRadius.circular(12),
    border: Border.all(
    color: colorScheme.outline.withOpacity(0.4),
    ),
    ),
    child: Row(
    children: [
    Icon(Icons.person_outline_rounded,
    color: colorScheme.primary),
    const SizedBox(width: 12),
    Expanded(
    child: Text(
    _name.text.isNotEmpty
    ? 'Hello, ${_name.text}!'
        : 'Setting up your profile…',
    style: theme.textTheme.bodyLarge?.copyWith(
    color: colorScheme.onSurface,
    fontWeight: FontWeight.w500,
    ),
    ),
    ),
    ],
    ),
    ),
    const SizedBox(height: 16),
    ],

    // ── Skin type heading ──────────────────────────────────────
    Text(
    'Select your skin type',
    style: theme.textTheme.titleMedium?.copyWith(
    fontWeight: FontWeight.w600,
    ),
    ),
    const SizedBox(height: 16),

    // ── Skin type grid ─────────────────────────────────────────
    GridView.builder(
    shrinkWrap: true,
    physics: const NeverScrollableScrollPhysics(),
    gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
    crossAxisCount: 3,
    crossAxisSpacing: 16,
    mainAxisSpacing: 16,
    childAspectRatio: 1.4,
    ),
    itemCount: _skinTypes.length,
    itemBuilder: (context, index) {
    final type       = _skinTypes[index];
    final isSelected = _skinType == type['name'];
    return GestureDetector(
    onTap: () =>
    setState(() => _skinType = type['name'] as String),
    child: AnimatedContainer(
    duration: const Duration(milliseconds: 200),
    decoration: BoxDecoration(
    color: isSelected
    ? colorScheme.primaryContainer
        : colorScheme.surfaceContainerLow,
    borderRadius: BorderRadius.circular(20),
    border: Border.all(
    color: isSelected
    ? colorScheme.primary
        : colorScheme.outline.withOpacity(0.5),
    width: isSelected ? 2 : 1,
    ),
    ),
    child: Column(
    mainAxisAlignment: MainAxisAlignment.center,
    children: [
    Icon(
    type['icon'] as IconData,
    size: 32,
    color: isSelected
    ? colorScheme.onPrimaryContainer
        : colorScheme.onSurfaceVariant,
    ),
    const SizedBox(height: 8),
    Text(
    type['name'] as String,
    style: theme.textTheme.titleSmall?.copyWith(
    fontWeight: isSelected
    ? FontWeight.bold
        : FontWeight.w500,
    color: isSelected
    ? colorScheme.onPrimaryContainer
        : colorScheme.onSurface,
    ),
    ),
    ],
    ),
    ),
    );
    },
    ),

    const SizedBox(height: 5),

    // ── Submit button ──────────────────────────────────────────
    FilledButton(
    onPressed: () async {
    if (_formKey.currentState!.validate()) {
    await context.read<AppState>().saveProfile(
    // For registered users _name is auto-filled;
    // for guests it was manually entered.
    name: _name.text.trim(),
    type: _skinType,
    );
    if (!mounted) return;
    Navigator.pushReplacement(
    context,
    MaterialPageRoute(
    builder: (_) => const HomeScreen()),
    );
    }
    },
    child: const Text('Start My Journey →'),
    ),

    const SizedBox(height: 10),
    Center(
    child: Text(
    'Well use this to recommend products and routines',
    style: theme.textTheme.bodySmall,
    textAlign: TextAlign.center,
    ),
    ),
    ],
    ),
    ),
    ),
    ),
    );
  }
}