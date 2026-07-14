import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:skin_care/services/notification_service.dart';

class RemindersScreen extends StatefulWidget {
  const RemindersScreen({super.key});

  @override
  State<RemindersScreen> createState() => _RemindersScreenState();
}

class _RemindersScreenState extends State<RemindersScreen> {
  TimeOfDay _selectedTime = const TimeOfDay(hour: 21, minute: 0);
  bool _enabled   = false;
  bool _loading   = true;
  bool _saving    = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final prefs  = await SharedPreferences.getInstance();
    final hour   = prefs.getInt('reminderHour')    ?? 21;
    final minute = prefs.getInt('reminderMinute')  ?? 0;
    final enabled = prefs.getBool('reminderEnabled') ?? false;
    if (!mounted) return;
    setState(() {
      _selectedTime = TimeOfDay(hour: hour, minute: minute);
      _enabled      = enabled;
      _loading      = false;
    });
  }

  Future<void> _pickTime() async {
    final picked = await showTimePicker(
      context: context,
      initialTime: _selectedTime,
    );
    if (picked != null && mounted) {
      setState(() => _selectedTime = picked);
    }
  }

  Future<void> _save() async {
    setState(() => _saving = true);
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setInt('reminderHour',    _selectedTime.hour);
      await prefs.setInt('reminderMinute',  _selectedTime.minute);
      await prefs.setBool('reminderEnabled', _enabled);

      if (_enabled) {
        await NotificationService.instance.scheduleDailyReminder(
          hour:   _selectedTime.hour,
          minute: _selectedTime.minute,
        );
      } else {
        await NotificationService.instance.cancelDailyReminder();
      }

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Row(children: [
            const Icon(Icons.check_circle_rounded,
                color: Colors.white, size: 18),
            const SizedBox(width: 10),
            Text(_enabled
                ? 'Reminder set for ${_selectedTime.format(context)}'
                : 'Reminder disabled'),
          ]),
          backgroundColor: _enabled
              ? const Color(0xFF2E7D32) : const Color(0xFF616161),
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(10)),
        ),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed to save: $e')),
      );
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;

    return Scaffold(
      backgroundColor: cs.surface,
      appBar: AppBar(
        title: Text('Reminders',
            style: tt.titleLarge?.copyWith(fontWeight: FontWeight.w700)),
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : ListView(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
        children: [

          // ── Header illustration ───────────────────────────────────────
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: cs.primaryContainer,
              borderRadius: BorderRadius.circular(20),
            ),
            child: Column(children: [
              Container(
                width: 68, height: 68,
                decoration: BoxDecoration(
                    color: cs.onPrimaryContainer.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(18)),
                child: Icon(Icons.notifications_active_rounded,
                    color: cs.onPrimaryContainer, size: 34),
              ),
              const SizedBox(height: 12),
              Text('Daily Skincare Reminder',
                  style: tt.titleMedium?.copyWith(
                      fontWeight: FontWeight.w800,
                      color: cs.onPrimaryContainer)),
              const SizedBox(height: 6),
              Text(
                'Get a daily nudge to keep your\nskincare routine on track.',
                textAlign: TextAlign.center,
                style: tt.bodySmall?.copyWith(
                    color: cs.onPrimaryContainer.withOpacity(0.75),
                    height: 1.5),
              ),
            ]),
          ),
          const SizedBox(height: 20),

          // ── Enable toggle ─────────────────────────────────────────────
          Container(
            decoration: BoxDecoration(
              color: _enabled
                  ? const Color(0xFFE8F5E9)
                  : cs.surfaceContainerLow,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: _enabled
                    ? const Color(0xFF2E7D32).withOpacity(0.3)
                    : cs.outline.withOpacity(0.2),
              ),
            ),
            child: SwitchListTile(
              contentPadding: const EdgeInsets.fromLTRB(16, 4, 12, 4),
              title: Text('Enable Daily Reminder',
                  style: tt.labelLarge?.copyWith(
                      fontWeight: FontWeight.w700)),
              subtitle: Text(
                _enabled
                    ? 'Reminder is active'
                    : 'Tap to enable daily reminders',
                style: tt.bodySmall?.copyWith(
                    color: _enabled
                        ? const Color(0xFF2E7D32)
                        : cs.onSurfaceVariant),
              ),
              secondary: Container(
                width: 40, height: 40,
                decoration: BoxDecoration(
                  color: _enabled
                      ? const Color(0xFF2E7D32).withOpacity(0.12)
                      : cs.outline.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(
                  _enabled
                      ? Icons.notifications_active_rounded
                      : Icons.notifications_off_outlined,
                  color: _enabled
                      ? const Color(0xFF2E7D32)
                      : cs.onSurfaceVariant,
                  size: 20,
                ),
              ),
              value: _enabled,
              onChanged: (v) => setState(() => _enabled = v),
            ),
          ),
          const SizedBox(height: 14),

          // ── Time picker ───────────────────────────────────────────────
          AnimatedOpacity(
            opacity: _enabled ? 1.0 : 0.45,
            duration: const Duration(milliseconds: 250),
            child: Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: cs.surfaceContainerLow,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                    color: cs.outline.withOpacity(0.2)),
              ),
              child: Row(children: [
                Container(
                  width: 40, height: 40,
                  decoration: BoxDecoration(
                      color: cs.primaryContainer,
                      borderRadius: BorderRadius.circular(10)),
                  child: Icon(Icons.access_time_rounded,
                      color: cs.onPrimaryContainer, size: 20),
                ),
                const SizedBox(width: 14),
                Expanded(child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Reminder Time',
                          style: tt.labelLarge?.copyWith(
                              fontWeight: FontWeight.w700)),
                      const SizedBox(height: 2),
                      Text(_selectedTime.format(context),
                          style: tt.titleMedium?.copyWith(
                              fontWeight: FontWeight.w800,
                              color: cs.primary)),
                    ])),
                OutlinedButton(
                  onPressed: _enabled ? _pickTime : null,
                  style: OutlinedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 16, vertical: 10),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10)),
                  ),
                  child: const Text('Change'),
                ),
              ]),
            ),
          ),
          const SizedBox(height: 14),

          // ── Info card ─────────────────────────────────────────────────
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: cs.surfaceContainerLow,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(
                  color: cs.outline.withOpacity(0.15)),
            ),
            child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(Icons.info_outline_rounded,
                      size: 16, color: cs.onSurfaceVariant),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      'You will receive one notification daily at the selected time '
                          'to remind you to complete your skincare routine.',
                      style: tt.bodySmall?.copyWith(
                          color: cs.onSurfaceVariant, height: 1.5),
                    ),
                  ),
                ]),
          ),
          const SizedBox(height: 28),

          // ── Save button ───────────────────────────────────────────────
          FilledButton.icon(
            onPressed: _saving ? null : _save,
            style: FilledButton.styleFrom(
              minimumSize: const Size(double.infinity, 52),
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14)),
            ),
            icon: _saving
                ? const SizedBox(
                width: 18, height: 18,
                child: CircularProgressIndicator(
                    strokeWidth: 2, color: Colors.white))
                : const Icon(Icons.save_rounded),
            label: Text(
              _saving ? 'Saving...' : 'Save Reminder',
              style: const TextStyle(
                  fontWeight: FontWeight.w700, fontSize: 15),
            ),
          ),
        ],
      ),
    );
  }
}