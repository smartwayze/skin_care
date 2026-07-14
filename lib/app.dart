import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:skin_care/core/theme/app_theme.dart';
import 'package:skin_care/main.dart';
import 'package:skin_care/screens/splash_screen.dart';
import 'package:skin_care/services/notification_service.dart';
import 'package:skin_care/state/app_state.dart';

class SkinCareApp extends StatefulWidget {
  const SkinCareApp({super.key});

  @override
  State<SkinCareApp> createState() => _SkinCareAppState();
}

class _SkinCareAppState extends State<SkinCareApp> {

  @override
  void initState() {
    super.initState();
    // Listen after first frame so overlay is ready
    WidgetsBinding.instance.addPostFrameCallback((_) {
      NotificationService.instance.inAppStream.listen((notif) {
        final context = navigatorKey.currentContext;
        if (context == null) return;

        final overlay = Overlay.of(context);
        late OverlayEntry entry;

        entry = OverlayEntry(
          builder: (_) => _InAppBanner(
            notif: notif,
            onDismiss: () {
              if (entry.mounted) entry.remove();
            },
          ),
        );

        overlay.insert(entry);
        Future.delayed(const Duration(seconds: 4), () {
          if (entry.mounted) entry.remove();
        });
      });
    });
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final index = state.paletteIndex % AppTheme.seedColors.length;
    return MaterialApp(
      navigatorKey: navigatorKey,
      debugShowCheckedModeBanner: false,
      title: 'Intelligent Skin Care',
      themeMode: state.themeMode,
      theme: AppTheme.lightTheme(index),
      darkTheme: AppTheme.darkTheme(index),
      home: const SplashScreen(),
    );
  }
}

// ── In-app banner overlay ─────────────────────────────────────────────────────
class _InAppBanner extends StatefulWidget {
  final InAppNotification notif;
  final VoidCallback onDismiss;

  const _InAppBanner({required this.notif, required this.onDismiss});

  @override
  State<_InAppBanner> createState() => _InAppBannerState();
}

class _InAppBannerState extends State<_InAppBanner>
    with SingleTickerProviderStateMixin {
  late AnimationController _ctrl;
  late Animation<Offset> _slide;
  late Animation<double> _fade;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 300),
    );
    _slide = Tween<Offset>(
      begin: const Offset(0, -1),
      end: Offset.zero,
    ).animate(CurvedAnimation(parent: _ctrl, curve: Curves.easeOut));
    _fade = CurvedAnimation(parent: _ctrl, curve: Curves.easeOut);
    _ctrl.forward();
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  Future<void> _dismiss() async {
    await _ctrl.reverse();
    widget.onDismiss();
  }

  IconData get _icon {
    switch (widget.notif.type) {
      case 'scan':     return Icons.document_scanner_outlined;
      case 'reminder': return Icons.alarm_outlined;
      default:         return Icons.eco_outlined;
    }
  }

  Color _iconBg(ColorScheme cs) {
    switch (widget.notif.type) {
      case 'scan':     return cs.primaryContainer;
      case 'reminder': return cs.tertiaryContainer;
      default:         return cs.secondaryContainer;
    }
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;

    return Positioned(
      top: MediaQuery.of(context).padding.top + 8,
      left: 12,
      right: 12,
      child: SlideTransition(
        position: _slide,
        child: FadeTransition(
          opacity: _fade,
          child: Material(
            color: Colors.transparent,
            child: Container(
              padding: const EdgeInsets.symmetric(
                  horizontal: 14, vertical: 12),
              decoration: BoxDecoration(
                color: cs.surface,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: cs.outlineVariant),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.08),
                    blurRadius: 12,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Row(
                children: [
                  CircleAvatar(
                    radius: 18,
                    backgroundColor: _iconBg(cs),
                    child: Icon(_icon, size: 17),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          widget.notif.title,
                          style: const TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          widget.notif.body,
                          style: TextStyle(
                            fontSize: 12,
                            color: cs.onSurfaceVariant,
                          ),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  GestureDetector(
                    onTap: _dismiss,
                    child: Icon(Icons.close,
                        size: 16, color: cs.onSurfaceVariant),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}