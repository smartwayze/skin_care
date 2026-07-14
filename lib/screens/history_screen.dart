import 'dart:io';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:skin_care/state/app_state.dart';
import 'package:skin_care/services/model_service.dart';

class HistoryScreen extends StatelessWidget {
  const HistoryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final history = context.watch<AppState>().history;
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;

    return Scaffold(
      backgroundColor: cs.surface,
      appBar: AppBar(
        title: Text('History & Progress',
            style: tt.titleLarge?.copyWith(fontWeight: FontWeight.w700)),
        actions: [
          if (history.isNotEmpty)
            IconButton(
              icon: const Icon(Icons.delete_sweep_rounded),
              tooltip: 'Clear all',
              onPressed: () => _confirmClearAll(context),
            ),
        ],
      ),
      body: history.isEmpty
          ? _EmptyState()
          : Column(children: [
        _SummaryBar(history: history),
        Expanded(
          child: ListView.builder(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
            itemCount: history.length,
            itemBuilder: (_, i) => _HistoryCard(
              entry: history[i],
              onDelete: () =>
                  context.read<AppState>().deleteEntry(history[i].id),
            ),
          ),
        ),
      ]),
    );
  }

  void _confirmClearAll(BuildContext context) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Clear All History'),
        content: const Text('This will permanently delete all analysis records.'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel')),
          FilledButton(
            style: FilledButton.styleFrom(
                backgroundColor: Theme.of(context).colorScheme.error),
            onPressed: () {
              context.read<AppState>().clearAll();
              Navigator.pop(context);
            },
            child: const Text('Clear All'),
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
//  Summary bar at the top
// ─────────────────────────────────────────────────────────────────────────────
class _SummaryBar extends StatelessWidget {
  final List<HistoryEntry> history;
  const _SummaryBar({required this.history});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;

    final total     = history.length;
    final malignant = history.where((e) => e.isMalignant).length;
    final benign    = total - malignant;
    final avgConf   = total == 0 ? 0.0
        : history.map((e) => e.confidence).reduce((a, b) => a + b) / total;

    return Container(
      margin: const EdgeInsets.fromLTRB(16, 12, 16, 4),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: cs.surfaceContainerLow,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: cs.outline.withOpacity(0.2)),
      ),
      child: Row(children: [
        _StatChip(label: 'Total', value: '$total',
            color: cs.primary, bg: cs.primaryContainer),
        const SizedBox(width: 10),
        _StatChip(label: 'Benign', value: '$benign',
            color: const Color(0xFF1B5E20), bg: const Color(0xFFE8F5E9)),
        const SizedBox(width: 10),
        _StatChip(label: 'Malignant', value: '$malignant',
            color: const Color(0xFFC62828), bg: const Color(0xFFFFEBEE)),
        const Spacer(),
        Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
          Text('Avg Confidence',
              style: tt.labelSmall?.copyWith(color: cs.onSurfaceVariant)),
          Text('${(avgConf * 100).toStringAsFixed(1)}%',
              style: tt.titleMedium?.copyWith(
                  fontWeight: FontWeight.w800, color: cs.primary)),
        ]),
      ]),
    );
  }
}

class _StatChip extends StatelessWidget {
  final String label, value;
  final Color color, bg;
  const _StatChip({required this.label, required this.value,
    required this.color, required this.bg});

  @override
  Widget build(BuildContext context) {
    final tt = Theme.of(context).textTheme;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(10)),
      child: Column(mainAxisSize: MainAxisSize.min, children: [
        Text(value, style: tt.titleMedium?.copyWith(
            fontWeight: FontWeight.w800, color: color)),
        Text(label, style: tt.labelSmall?.copyWith(color: color)),
      ]),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
//  History card
// ─────────────────────────────────────────────────────────────────────────────
class _HistoryCard extends StatelessWidget {
  final HistoryEntry entry;
  final VoidCallback onDelete;
  const _HistoryCard({required this.entry, required this.onDelete});

  @override
  Widget build(BuildContext context) {
    final tt = Theme.of(context).textTheme;
    final cs = Theme.of(context).colorScheme;

    final color   = entry.isMalignant
        ? const Color(0xFFC62828) : const Color(0xFF1B5E20);
    final bgColor = entry.isMalignant
        ? const Color(0xFFFFEBEE) : const Color(0xFFF1F8E9);
    final icon    = entry.isMalignant
        ? Icons.warning_rounded : Icons.check_circle_rounded;

    // Top 3 predictions
    final indexed = List.generate(entry.probs.length, (i) => i)
      ..sort((a, b) => entry.probs[b].compareTo(entry.probs[a]));
    final top3 = indexed.take(3).toList();

    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [

        // ── Header ──────────────────────────────────────────────────────────
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 14, 8, 10),
          child: Row(children: [
            // Image thumbnail or icon
            ClipRRect(
              borderRadius: BorderRadius.circular(10),
              child: entry.imagePath != null &&
                  File(entry.imagePath!).existsSync()
                  ? Image.file(File(entry.imagePath!),
                  width: 54, height: 54, fit: BoxFit.cover)
                  : Container(
                  width: 54, height: 54,
                  decoration: BoxDecoration(
                      color: color.withOpacity(0.12),
                      borderRadius: BorderRadius.circular(10)),
                  child: Icon(icon, color: color, size: 28)),
            ),
            const SizedBox(width: 12),
            Expanded(child: Column(
                crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(entry.label,
                  style: tt.titleSmall?.copyWith(
                      fontWeight: FontWeight.w800, color: color),
                  maxLines: 2, overflow: TextOverflow.ellipsis),
              const SizedBox(height: 3),
              Row(children: [
                Icon(Icons.access_time_rounded,
                    size: 12, color: const Color(0xFF757575)),
                const SizedBox(width: 4),
                Text(entry.formattedDate,
                    style: tt.labelSmall?.copyWith(
                        color: const Color(0xFF757575))),
              ]),
            ])),
            // Confidence badge
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              decoration: BoxDecoration(
                  color: color.withOpacity(0.12),
                  borderRadius: BorderRadius.circular(20)),
              child: Text(entry.confidencePercent,
                  style: tt.labelMedium?.copyWith(
                      color: color, fontWeight: FontWeight.w700)),
            ),
            // Delete button
            IconButton(
              icon: Icon(Icons.close_rounded,
                  size: 18, color: const Color(0xFF9E9E9E)),
              onPressed: () => _confirmDelete(context),
              tooltip: 'Delete',
            ),
          ]),
        ),

        // ── Malignant / Benign badge ─────────────────────────────────────────
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 10),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
            decoration: BoxDecoration(
                color: color.withOpacity(0.10),
                borderRadius: BorderRadius.circular(20)),
            child: Row(mainAxisSize: MainAxisSize.min, children: [
              Icon(entry.isMalignant
                  ? Icons.dangerous_rounded : Icons.verified_rounded,
                  size: 13, color: color),
              const SizedBox(width: 5),
              Text(entry.isMalignant
                  ? 'Potentially Malignant' : 'Benign / Non-critical',
                  style: tt.labelSmall?.copyWith(
                      color: color, fontWeight: FontWeight.w700)),
            ]),
          ),
        ),

        // ── Top 3 predictions bar ────────────────────────────────────────────
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 14),
          child: Column(children: [
            Divider(height: 1, color: color.withOpacity(0.2)),
            const SizedBox(height: 10),
            ...top3.map((i) {
              final label = PredictionResult.humanLabels[i] ?? 'Class $i';
              final val   = entry.probs[i];
              final isTop = i == entry.probs.indexOf(
                  entry.probs.reduce((a, b) => a > b ? a : b));
              return Padding(
                padding: const EdgeInsets.only(bottom: 7),
                child: Row(children: [
                  Expanded(
                    flex: 4,
                    child: Text(label,
                        style: tt.labelSmall?.copyWith(
                            color: isTop ? color : const Color(0xFF616161),
                            fontWeight: isTop
                                ? FontWeight.w700 : FontWeight.w400),
                        maxLines: 1, overflow: TextOverflow.ellipsis),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    flex: 3,
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(4),
                      child: LinearProgressIndicator(
                        value: val, minHeight: 6,
                        backgroundColor: const Color(0xFFE0E0E0),
                        valueColor: AlwaysStoppedAnimation<Color>(
                            isTop ? color : const Color(0xFF9E9E9E)),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  SizedBox(
                    width: 40,
                    child: Text('${(val * 100).toStringAsFixed(1)}%',
                        textAlign: TextAlign.right,
                        style: tt.labelSmall?.copyWith(
                            color: isTop ? color : const Color(0xFF9E9E9E),
                            fontWeight: FontWeight.w700)),
                  ),
                ]),
              );
            }),
          ]),
        ),
      ]),
    );
  }

  void _confirmDelete(BuildContext context) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Delete Record'),
        content: const Text('Remove this analysis from history?'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel')),
          FilledButton(
            style: FilledButton.styleFrom(
                backgroundColor: Theme.of(context).colorScheme.error),
            onPressed: () { Navigator.pop(context); onDelete(); },
            child: const Text('Delete'),
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
//  Empty state
// ─────────────────────────────────────────────────────────────────────────────
class _EmptyState extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          Container(
            width: 88, height: 88,
            decoration: BoxDecoration(
                color: cs.primaryContainer,
                borderRadius: BorderRadius.circular(24)),
            child: Icon(Icons.history_rounded,
                color: cs.onPrimaryContainer, size: 44),
          ),
          const SizedBox(height: 20),
          Text('No Analysis Yet',
              style: tt.titleLarge?.copyWith(fontWeight: FontWeight.w800)),
          const SizedBox(height: 8),
          Text(
            'Your skin analysis history will appear here.\n'
                'Go to Skin Analysis to get started.',
            textAlign: TextAlign.center,
            style: tt.bodyMedium?.copyWith(
                color: cs.onSurfaceVariant, height: 1.6),
          ),
        ]),
      ),
    );
  }
}