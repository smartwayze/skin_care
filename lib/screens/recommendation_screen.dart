import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:skin_care/services/model_service.dart';
import 'package:skin_care/state/app_state.dart';

class RecommendationScreen extends StatefulWidget {
  const RecommendationScreen({super.key});

  @override
  State<RecommendationScreen> createState() => _RecommendationScreenState();
}

class _RecommendationScreenState extends State<RecommendationScreen> {
  List<({String productName, String brand, String category})> _cosmetics = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() => _loading = true);

    final state  = context.read<AppState>();
    final latest = state.history.isNotEmpty ? state.history.first : null;

    if (latest != null) {
      // Same exact method as analysis_screen uses
      final classIndex = latest.probs.indexOf(
          latest.probs.reduce((a, b) => a > b ? a : b));
      final recs = ModelService.instance.getCosmetics(classIndex);
      setState(() {
        _cosmetics = recs;
        _loading   = false;
      });
    } else {
      setState(() {
        _cosmetics = [];
        _loading   = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final cs     = Theme.of(context).colorScheme;
    final tt     = Theme.of(context).textTheme;
    final state  = context.watch<AppState>();
    final latest = state.history.isNotEmpty ? state.history.first : null;

    return Scaffold(
      backgroundColor: cs.surface,
      appBar: AppBar(
        title: Text('Recommendations',
            style: tt.titleLarge?.copyWith(fontWeight: FontWeight.w700)),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh_rounded),
            tooltip: 'Refresh',
            onPressed: _load,
          ),
        ],
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : ListView(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 32),
        children: [

          // ── Latest Scan Banner ────────────────────────────────────────
          if (latest != null) ...[
            _buildScanBanner(latest, cs, tt),
            const SizedBox(height: 20),
          ],

          // ── No history yet ────────────────────────────────────────────
          if (latest == null) ...[
            _buildNoScanCard(cs, tt),
            const SizedBox(height: 20),
          ],

          // ── Analysis-based recs ───────────────────────────────────────
          if (latest != null) ...[
            _SectionHeader(
              icon: Icons.biotech_rounded,
              title: 'Based on Your Latest Scan',
              color: latest.isMalignant
                  ? const Color(0xFFC62828)
                  : const Color(0xFF2E7D32),
            ),
            const SizedBox(height: 10),
            _buildConditionCard(latest, cs, tt),
            const SizedBox(height: 20),
          ],

          // ── General tips ──────────────────────────────────────────────
          _SectionHeader(
            icon: Icons.tips_and_updates_rounded,
            title: 'Skin Care Tips',
            color: cs.primary,
          ),
          const SizedBox(height: 10),
          _buildGeneralTips(state.skinType, cs, tt),
          const SizedBox(height: 20),

          // ── Recommended Products (same as analysis screen) ────────────
          _SectionHeader(
            icon: Icons.spa_rounded,
            title: 'Recommended Products',
            color: const Color(0xFF00695C),
          ),
          const SizedBox(height: 10),
          if (_cosmetics.isEmpty)
            _buildNoProductsCard(cs, tt)
          else
            ..._cosmetics.map((rec) => _buildProductCard(rec, cs, tt)),
        ],
      ),
    );
  }

  // ── Latest scan banner ──────────────────────────────────────────────────────
  Widget _buildScanBanner(HistoryEntry entry, ColorScheme cs, TextTheme tt) {
    final color = entry.isMalignant
        ? const Color(0xFFC62828) : const Color(0xFF2E7D32);
    final bg    = entry.isMalignant
        ? const Color(0xFFFFEBEE) : const Color(0xFFF1F8E9);
    final icon  = entry.isMalignant
        ? Icons.warning_rounded : Icons.check_circle_rounded;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: Row(children: [
        Container(
          width: 50, height: 50,
          decoration: BoxDecoration(
              color: color.withOpacity(0.12),
              borderRadius: BorderRadius.circular(14)),
          child: Icon(icon, color: color, size: 26),
        ),
        const SizedBox(width: 14),
        Expanded(child: Column(
            crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text('Latest Scan',
              style: tt.labelSmall?.copyWith(
                  color: color.withOpacity(0.8),
                  fontWeight: FontWeight.w600,
                  letterSpacing: 0.5)),
          const SizedBox(height: 3),
          Text(entry.label,
              style: tt.titleSmall?.copyWith(
                  fontWeight: FontWeight.w800, color: color),
              maxLines: 2, overflow: TextOverflow.ellipsis),
          const SizedBox(height: 2),
          Text(entry.formattedDate,
              style: tt.labelSmall?.copyWith(color: color.withOpacity(0.7))),
        ])),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
          decoration: BoxDecoration(
              color: color.withOpacity(0.12),
              borderRadius: BorderRadius.circular(20)),
          child: Text(entry.confidencePercent,
              style: tt.labelMedium?.copyWith(
                  color: color, fontWeight: FontWeight.w700)),
        ),
      ]),
    );
  }

  // ── Condition-specific advice card ──────────────────────────────────────────
  Widget _buildConditionCard(
      HistoryEntry entry, ColorScheme cs, TextTheme tt) {
    final color = entry.isMalignant
        ? const Color(0xFFC62828) : const Color(0xFF2E7D32);
    final bg    = entry.isMalignant
        ? const Color(0xFFFFEBEE) : const Color(0xFFF1F8E9);
    final advice = _getConditionAdvice(entry.label, entry.isMalignant);

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: color.withOpacity(0.25)),
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        // Badge
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
          decoration: BoxDecoration(
              color: color.withOpacity(0.12),
              borderRadius: BorderRadius.circular(20)),
          child: Row(mainAxisSize: MainAxisSize.min, children: [
            Icon(
                entry.isMalignant
                    ? Icons.dangerous_rounded : Icons.verified_rounded,
                size: 13, color: color),
            const SizedBox(width: 5),
            Text(
                entry.isMalignant
                    ? 'Potentially Malignant' : 'Benign / Non-critical',
                style: tt.labelSmall?.copyWith(
                    color: color, fontWeight: FontWeight.w700)),
          ]),
        ),
        const SizedBox(height: 12),
        Text(advice.$1,
            style: tt.labelMedium?.copyWith(
                fontWeight: FontWeight.w700, color: color)),
        const SizedBox(height: 6),
        Text(advice.$2,
            style: tt.bodySmall?.copyWith(
                color: const Color(0xFF616161), height: 1.55)),
        const SizedBox(height: 12),
        // Action box
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
              color: color.withOpacity(0.08),
              borderRadius: BorderRadius.circular(10)),
          child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Icon(Icons.medical_services_outlined, color: color, size: 18),
            const SizedBox(width: 10),
            Expanded(child: Column(
                crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text('Recommended Action',
                  style: tt.labelSmall?.copyWith(
                      fontWeight: FontWeight.w700, color: color)),
              const SizedBox(height: 4),
              Text(advice.$3,
                  style: tt.bodySmall?.copyWith(
                      color: const Color(0xFF616161), height: 1.5)),
            ])),
          ]),
        ),
      ]),
    );
  }

  // ── General tips ────────────────────────────────────────────────────────────
  Widget _buildGeneralTips(String skinType, ColorScheme cs, TextTheme tt) {
    final tips = <(IconData, Color, String, String)>[
      (Icons.wb_sunny_outlined,   const Color(0xFFF57F17),
      'Daily SPF Protection',
      'Apply sunscreen SPF 30+ every morning, even on cloudy days. Reapply every 2 hours outdoors.'),
      (Icons.science_outlined,    const Color(0xFF1565C0),
      'Patch Test New Products',
      'Always patch-test new skincare for 24–48 hours before full use to avoid reactions.'),
      (Icons.water_drop_outlined, const Color(0xFF00838F),
      'Stay Hydrated',
      'Drink at least 8 glasses of water daily. Hydration directly affects skin elasticity.'),
      (Icons.nightlight_outlined, const Color(0xFF6A1B9A),
      'Night Routine',
      'Cleanse and moisturise every night. Skin repairs itself while you sleep.'),
      if (skinType.isNotEmpty)
        (Icons.face_outlined, cs.primary,
        '$skinType Skin Tip',
        _skinTypeTip(skinType)),
    ];

    return Column(
      children: tips.map((t) => Container(
        margin: const EdgeInsets.only(bottom: 10),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: t.$2.withOpacity(0.06),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: t.$2.withOpacity(0.2)),
        ),
        child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Container(
            width: 40, height: 40,
            decoration: BoxDecoration(
                color: t.$2.withOpacity(0.12),
                borderRadius: BorderRadius.circular(10)),
            child: Icon(t.$1, color: t.$2, size: 20),
          ),
          const SizedBox(width: 12),
          Expanded(child: Column(
              crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(t.$3, style: tt.labelLarge?.copyWith(
                fontWeight: FontWeight.w700, color: t.$2)),
            const SizedBox(height: 4),
            Text(t.$4, style: tt.bodySmall?.copyWith(
                color: const Color(0xFF616161), height: 1.5)),
          ])),
        ]),
      )).toList(),
    );
  }

  // ── Product card — exactly same style as analysis_screen ───────────────────
  Widget _buildProductCard(
      ({String productName, String brand, String category}) rec,
      ColorScheme cs,
      TextTheme tt,
      ) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
          color: cs.surfaceContainerLow,
          borderRadius: BorderRadius.circular(14)),
      child: Row(children: [
        Container(
          width: 42, height: 42,
          decoration: BoxDecoration(
              color: cs.primaryContainer,
              borderRadius: BorderRadius.circular(10)),
          child: Icon(Icons.spa_rounded,
              color: cs.onPrimaryContainer, size: 22),
        ),
        const SizedBox(width: 12),
        Expanded(child: Column(
            crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(rec.brand,
              style: tt.labelLarge?.copyWith(fontWeight: FontWeight.w700)),
          Text(rec.category,
              style: tt.bodySmall?.copyWith(color: cs.onSurfaceVariant)),
        ])),
        Icon(Icons.arrow_forward_ios_rounded,
            size: 14, color: cs.onSurfaceVariant),
      ]),
    );
  }

  // ── No scan card ────────────────────────────────────────────────────────────
  Widget _buildNoScanCard(ColorScheme cs, TextTheme tt) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: cs.surfaceContainerLow,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: cs.outline.withOpacity(0.2)),
      ),
      child: Row(children: [
        Icon(Icons.info_outline_rounded, color: cs.primary, size: 28),
        const SizedBox(width: 14),
        Expanded(child: Column(
            crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text('No Analysis Yet',
              style: tt.labelLarge?.copyWith(fontWeight: FontWeight.w700)),
          const SizedBox(height: 4),
          Text(
              'Run a skin analysis first to get personalised recommendations.',
              style: tt.bodySmall?.copyWith(
                  color: cs.onSurfaceVariant, height: 1.4)),
        ])),
      ]),
    );
  }

  // ── No products card ────────────────────────────────────────────────────────
  Widget _buildNoProductsCard(ColorScheme cs, TextTheme tt) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: cs.surfaceContainerLow,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(children: [
        Icon(Icons.info_outline_rounded,
            color: cs.onSurfaceVariant, size: 20),
        const SizedBox(width: 10),
        Expanded(child: Text(
          'No products found. Run an analysis first.',
          style: tt.bodySmall?.copyWith(color: cs.onSurfaceVariant),
        )),
      ]),
    );
  }

  // ── Condition advice (title, description, action) ───────────────────────────
  (String, String, String) _getConditionAdvice(String label, bool isMalig) {
    final l = label.toLowerCase();
    if (l.contains('melanoma') || l.contains('cancer')) {
      return (
      'Melanoma / Skin Cancer Alert',
      'Your scan shows characteristics associated with melanoma. This is a serious condition that requires immediate professional evaluation.',
      'Book an appointment with a dermatologist or oncologist immediately. Do not delay — early detection is critical.',
      );
    }
    if (l.contains('lupus')) {
      return (
      'Lupus / Connective Tissue Disease',
      'Lupus can affect skin and internal organs. Medical supervision is essential.',
      'Consult a rheumatologist. Use high-SPF sunscreen and avoid prolonged sun exposure as UV rays can trigger flares.',
      );
    }
    if (l.contains('actinic') || l.contains('basal')) {
      return (
      'Actinic Keratosis / Basal Cell Carcinoma',
      'This pre-cancerous or cancerous lesion requires professional evaluation.',
      'See a dermatologist promptly. Avoid sun exposure on the affected area and use SPF 50+ daily.',
      );
    }
    if (l.contains('acne') || l.contains('rosacea')) {
      return (
      'Acne & Rosacea Care',
      'Acne and rosacea are manageable with the right routine. Avoid touching your face and keep skin clean.',
      'Use gentle cleansers with salicylic acid or niacinamide. Keep pillowcases clean and reduce dairy/sugar intake.',
      );
    }
    if (l.contains('eczema') || l.contains('atopic')) {
      return (
      'Eczema Management',
      'Eczema causes dry, itchy skin that flares with triggers like stress or allergens.',
      'Moisturise immediately after bathing. Use fragrance-free products and avoid hot showers.',
      );
    }
    if (l.contains('psoriasis') || l.contains('lichen')) {
      return (
      'Psoriasis / Lichen Planus',
      'Psoriasis causes rapid skin cell buildup. Keeping skin moisturised helps reduce flaking.',
      'Moderate sun exposure can help. Avoid skin injuries and stress triggers. Consult a dermatologist for prescription treatment.',
      );
    }
    if (l.contains('fungal') || l.contains('ringworm') || l.contains('tinea')) {
      return (
      'Fungal Infection Care',
      'Fungal infections spread easily. Keep the area clean and dry.',
      'Use antifungal creams as directed. Avoid sharing towels or clothing. See a doctor if it spreads.',
      );
    }
    if (l.contains('urticaria') || l.contains('hives')) {
      return (
      'Urticaria / Hives',
      'Hives are often triggered by allergens, stress, or certain foods.',
      'Antihistamines can provide relief. Identify and avoid triggers. See a doctor if hives persist more than 6 weeks.',
      );
    }
    if (isMalig) {
      return (
      'Potentially Malignant Condition',
      'Your scan shows characteristics that may indicate a serious condition.',
      'Please consult a certified dermatologist as soon as possible for a proper diagnosis.',
      );
    }
    return (
    'Benign Condition Detected',
    'Your scan appears to show a benign or manageable skin condition.',
    'Monitor the area using the ABCDE rule (Asymmetry, Border, Colour, Diameter, Evolution). Schedule annual skin checks.',
    );
  }

  // ── Skin type tip ───────────────────────────────────────────────────────────
  String _skinTypeTip(String type) {
    switch (type.toLowerCase()) {
      case 'oily':
        return 'Use oil-free, non-comedogenic products. A gentle salicylic acid cleanser helps control excess sebum.';
      case 'dry':
        return 'Use rich cream-based moisturisers with hyaluronic acid. Avoid harsh cleansers that strip natural oils.';
      case 'combination':
        return 'Apply lighter moisturiser on the T-zone and richer cream on dry areas. Use a gentle foaming cleanser.';
      case 'sensitive':
        return 'Choose fragrance-free, hypoallergenic products. Avoid over-exfoliating to prevent irritation.';
      case 'normal':
        return 'Maintain your routine with a balanced cleanser and lightweight moisturiser. SPF is still essential daily.';
      default:
        return 'Follow a balanced cleanse → tone → moisturise → SPF routine tailored to your needs.';
    }
  }
}

// =============================================================================
//  Section Header
// =============================================================================
class _SectionHeader extends StatelessWidget {
  final IconData icon;
  final String   title;
  final Color    color;
  const _SectionHeader(
      {required this.icon, required this.title, required this.color});

  @override
  Widget build(BuildContext context) {
    final tt = Theme.of(context).textTheme;
    return Row(children: [
      Container(
        width: 32, height: 32,
        decoration: BoxDecoration(
            color: color.withOpacity(0.12),
            borderRadius: BorderRadius.circular(8)),
        child: Icon(icon, size: 18, color: color),
      ),
      const SizedBox(width: 10),
      Text(title,
          style: tt.titleSmall?.copyWith(
              fontWeight: FontWeight.w800, color: color)),
    ]);
  }
}