import 'dart:async';  // ← Required for StreamSubscription
import 'package:flutter/material.dart';
import 'package:skin_care/services/notification_service.dart';

class PushNotificationsScreen extends StatefulWidget {
  const PushNotificationsScreen({super.key});

  @override
  State<PushNotificationsScreen> createState() =>
      _PushNotificationsScreenState();
}

class _PushNotificationsScreenState extends State<PushNotificationsScreen> {
  bool notifsEnabled = true;
  final List<InAppNotification> _notifications = [];
  late final StreamSubscription<InAppNotification> _subscription;

  @override
  void initState() {
    super.initState();
    final service = NotificationService.instance;
    notifsEnabled = service.notificationsEnabled;

    // Load existing history
    _notifications.addAll(service.notificationHistory);

    // Listen to future notifications while screen is open
    _subscription = service.inAppStream.listen((notification) {
      setState(() {
        _notifications.insert(0, notification);
      });
    });
  }

  @override
  void dispose() {
    _subscription.cancel();
    super.dispose();
  }

  void _toggleNotifications(bool val) {
    setState(() => notifsEnabled = val);
    NotificationService.instance.setNotificationsEnabled(val);
  }

  void _dismiss(int index) {
    NotificationService.instance.removeNotificationAt(index);
    setState(() => _notifications.removeAt(index));
  }

  void _clearAll() {
    NotificationService.instance.clearAllNotifications();
    setState(() => _notifications.clear());
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;

    return Scaffold(
      backgroundColor: cs.surfaceContainerLowest,
      appBar: AppBar(
        backgroundColor: cs.surfaceContainerLowest,
        elevation: 0,
        title: const Text('Notifications'),
        actions: [
          if (_notifications.isNotEmpty)
            TextButton(
              onPressed: _clearAll,
              child: const Text('Clear all'),
            ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const _SectionLabel(label: 'TODAY'),
          _NotifCard(
            notifications: _notifications,
            onDismiss: _dismiss,
          ),
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 16),
            child: Divider(),
          ),
          const _SectionLabel(label: 'SETTINGS'),
          Card(
            elevation: 0,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
              side: BorderSide(
                color: notifsEnabled
                    ? cs.outlineVariant
                    : cs.error.withOpacity(0.3),
              ),
            ),
            child: SwitchListTile(
              value: notifsEnabled,
              onChanged: _toggleNotifications,
              title: Text(
                notifsEnabled
                    ? 'Notifications enabled'
                    : 'Notifications disabled',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                  color: notifsEnabled ? null : cs.error,
                ),
              ),
              subtitle: const Text(
                'Turn off to stop all popup alerts',
                style: TextStyle(fontSize: 12),
              ),
              secondary: Icon(
                notifsEnabled
                    ? Icons.notifications_outlined
                    : Icons.notifications_off_outlined,
                color: notifsEnabled ? null : cs.error,
              ),
            ),
          ),
          const SizedBox(height: 6),
          Text(
            'When off, no system popups will appear. In-app tips still show here.',
            style: theme.textTheme.bodySmall
                ?.copyWith(color: cs.onSurfaceVariant),
          ),
          const SizedBox(height: 24),
        ],
      ),
    );
  }
}

// ── Section label ─────────────────────────────────────────────────────────────
class _SectionLabel extends StatelessWidget {
  final String label;
  const _SectionLabel({required this.label});

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 8),
    child: Text(
      label,
      style: TextStyle(
        fontSize: 11,
        fontWeight: FontWeight.w600,
        letterSpacing: 0.8,
        color: Theme.of(context).colorScheme.onSurfaceVariant,
      ),
    ),
  );
}

// ── Notification card ─────────────────────────────────────────────────────────
class _NotifCard extends StatelessWidget {
  final List<InAppNotification> notifications;
  final void Function(int) onDismiss;

  const _NotifCard({
    required this.notifications,
    required this.onDismiss,
  });

  IconData _icon(String type) {
    switch (type) {
      case 'scan':
        return Icons.document_scanner_outlined;
      case 'reminder':
        return Icons.alarm_outlined;
      default:
        return Icons.eco_outlined;
    }
  }

  Color _iconBg(String type, ColorScheme cs) {
    switch (type) {
      case 'scan':
        return cs.primaryContainer.withOpacity(0.4);
      case 'reminder':
        return cs.tertiaryContainer.withOpacity(0.4);
      default:
        return cs.secondaryContainer.withOpacity(0.4);
    }
  }

  String _timeAgo(DateTime t) {
    final diff = DateTime.now().difference(t);
    if (diff.inMinutes < 1) return 'Just now';
    if (diff.inMinutes < 60) return '${diff.inMinutes}m ago';
    if (diff.inHours < 24) return '${diff.inHours}h ago';
    return '${diff.inDays}d ago';
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;

    if (notifications.isEmpty) {
      return Container(
        padding: const EdgeInsets.symmetric(vertical: 28),
        decoration: BoxDecoration(
          border: Border.all(color: cs.outlineVariant),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(
          children: [
            Icon(Icons.notifications_none_outlined,
                size: 30, color: cs.onSurfaceVariant),
            const SizedBox(height: 6),
            Text(
              'No notifications yet',
              style: TextStyle(fontSize: 13, color: cs.onSurfaceVariant),
            ),
          ],
        ),
      );
    }

    return Card(
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(color: cs.outlineVariant),
      ),
      child: Column(
        children: notifications.asMap().entries.map((e) {
          final i = e.key;
          final n = e.value;
          return Dismissible(
            key: Key('$i-${n.time}'),
            direction: DismissDirection.endToStart,
            onDismissed: (_) => onDismiss(i),
            background: Container(
              alignment: Alignment.centerRight,
              padding: const EdgeInsets.only(right: 16),
              decoration: BoxDecoration(
                color: cs.errorContainer,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(Icons.delete_outline, color: cs.error),
            ),
            child: ListTile(
              leading: CircleAvatar(
                radius: 18,
                backgroundColor: _iconBg(n.type, cs),
                child: Icon(_icon(n.type), size: 18),
              ),
              title: Text(
                n.title,
                style:
                const TextStyle(fontSize: 13, fontWeight: FontWeight.w500),
              ),
              subtitle: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    n.body,
                    style: const TextStyle(fontSize: 12),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  Text(
                    _timeAgo(n.time),
                    style: TextStyle(fontSize: 11, color: cs.onSurfaceVariant),
                  ),
                ],
              ),
              trailing: IconButton(
                icon: const Icon(Icons.close, size: 16),
                onPressed: () => onDismiss(i),
                color: cs.onSurfaceVariant,
                visualDensity: VisualDensity.compact,
              ),
              isThreeLine: true,
            ),
          );
        }).toList(),
      ),
    );
  }
}