import 'package:flutter/material.dart';

// ─────────────────────────────────────────────────────────────────────────────
//  Data models
// ─────────────────────────────────────────────────────────────────────────────
class _Article {
  final String title;
  final String summary;
  final String readTime;
  final IconData icon;
  final Color color;
  final List<String> content;

  const _Article({
    required this.title,
    required this.summary,
    required this.readTime,
    required this.icon,
    required this.color,
    required this.content,
  });
}

class _Category {
  final String name;
  final IconData icon;
  final Color color;
  final List<_Article> articles;

  const _Category({
    required this.name,
    required this.icon,
    required this.color,
    required this.articles,
  });
}

// ─────────────────────────────────────────────────────────────────────────────
//  Content data
// ─────────────────────────────────────────────────────────────────────────────
const _categories = [
  _Category(
    name: 'Skin Care Basics',
    icon: Icons.spa_rounded,
    color: Color(0xFF1565C0),
    articles: [
      _Article(
        title: 'Daily Cleansing Routine',
        summary: 'How to properly cleanse your skin morning and night.',
        readTime: '3 min',
        icon: Icons.water_drop_rounded,
        color: Color(0xFF1565C0),
        content: [
          'Cleanse your face twice daily — once in the morning and once before bed.',
          'Use lukewarm water. Hot water strips natural oils and can irritate skin.',
          'Choose a gentle, pH-balanced cleanser suitable for your skin type.',
          'Pat dry with a clean towel — never rub, as it causes friction and irritation.',
          'Follow immediately with a toner or moisturizer to lock in hydration.',
          'Never sleep with makeup on — it clogs pores and accelerates skin aging.',
        ],
      ),
      _Article(
        title: 'Moisturizing the Right Way',
        summary: 'Why moisturizing matters and how to do it correctly.',
        readTime: '4 min',
        icon: Icons.opacity_rounded,
        color: Color(0xFF1565C0),
        content: [
          'Moisturize while skin is still slightly damp to lock in hydration.',
          'Oily skin still needs moisturizer — use lightweight, oil-free formulas.',
          'Dry skin benefits from richer creams with ceramides and hyaluronic acid.',
          'Apply moisturizer in gentle upward strokes to promote circulation.',
          'Use a separate eye cream — the skin around eyes is thinner and more delicate.',
          'Reapply during the day if your skin feels tight or looks dull.',
        ],
      ),
      _Article(
        title: 'Sunscreen — Your Best Defense',
        summary: 'Why SPF is non-negotiable regardless of skin type.',
        readTime: '5 min',
        icon: Icons.wb_sunny_rounded,
        color: Color(0xFF1565C0),
        content: [
          'Apply SPF 30 or higher every day — even on cloudy days and indoors.',
          'UV rays penetrate windows and cause cumulative sun damage over time.',
          'Reapply sunscreen every 2 hours when outdoors or after sweating.',
          'Chemical sunscreens absorb UV rays; mineral (zinc oxide) sunscreens reflect them.',
          'Sunscreen is the single most effective anti-aging product available.',
          'Don\'t forget ears, neck, hands, and lips — commonly overlooked areas.',
        ],
      ),
    ],
  ),
  _Category(
    name: 'Common Conditions',
    icon: Icons.medical_information_rounded,
    color: Color(0xFFC62828),
    articles: [
      _Article(
        title: 'Understanding Acne',
        summary: 'Causes, types, and effective management strategies.',
        readTime: '6 min',
        icon: Icons.healing_rounded,
        color: Color(0xFFC62828),
        content: [
          'Acne occurs when hair follicles are clogged with oil and dead skin cells.',
          'Types include whiteheads, blackheads, papules, pustules, nodules, and cysts.',
          'Hormonal changes, stress, diet, and certain medications can trigger breakouts.',
          'Avoid squeezing or popping pimples — it spreads bacteria and causes scarring.',
          'Ingredients like benzoyl peroxide, salicylic acid, and niacinamide are proven to help.',
          'Persistent or severe acne should be evaluated by a dermatologist.',
        ],
      ),
      _Article(
        title: 'Eczema & Atopic Dermatitis',
        summary: 'Managing chronic skin inflammation and flare-ups.',
        readTime: '5 min',
        icon: Icons.favorite_rounded,
        color: Color(0xFFC62828),
        content: [
          'Eczema causes dry, itchy, and inflamed skin — it is not contagious.',
          'Common triggers include soaps, detergents, stress, sweat, and allergens.',
          'Moisturize immediately after bathing to trap moisture in the skin.',
          'Use fragrance-free, hypoallergenic products to reduce irritation.',
          'Topical corticosteroids can reduce inflammation during flare-ups.',
          'Identify and avoid personal triggers to reduce the frequency of flare-ups.',
        ],
      ),
      _Article(
        title: 'Psoriasis Explained',
        summary: 'What psoriasis is and how to manage it effectively.',
        readTime: '5 min',
        icon: Icons.info_rounded,
        color: Color(0xFFC62828),
        content: [
          'Psoriasis is an autoimmune condition causing rapid skin cell turnover.',
          'It appears as red, scaly patches most commonly on elbows, knees, and scalp.',
          'It is a chronic condition with periods of flare-up and remission.',
          'Stress, infections, and certain medications can trigger psoriasis flares.',
          'Treatment options include topical creams, phototherapy, and biologics.',
          'Lifestyle changes like stress management and avoiding smoking can help.',
        ],
      ),
      _Article(
        title: 'Recognizing Melanoma',
        summary: 'The ABCDE rule for early detection of skin cancer.',
        readTime: '4 min',
        icon: Icons.warning_rounded,
        color: Color(0xFFC62828),
        content: [
          'A — Asymmetry: one half of the mole does not match the other.',
          'B — Border: irregular, ragged, notched, or blurred edges.',
          'C — Color: variation in color including shades of brown, black, red, or white.',
          'D — Diameter: larger than 6mm (about the size of a pencil eraser).',
          'E — Evolution: any change in size, shape, color, or new symptoms.',
          'If you notice any of these signs, consult a dermatologist immediately.',
        ],
      ),
    ],
  ),
  _Category(
    name: 'Healthy Habits',
    icon: Icons.self_improvement_rounded,
    color: Color(0xFF1B5E20),
    articles: [
      _Article(
        title: 'Diet & Skin Health',
        summary: 'How what you eat directly impacts your skin.',
        readTime: '4 min',
        icon: Icons.restaurant_rounded,
        color: Color(0xFF1B5E20),
        content: [
          'Antioxidant-rich foods like berries, spinach, and nuts protect against skin damage.',
          'Omega-3 fatty acids (in salmon, walnuts) reduce inflammation and keep skin supple.',
          'Excess sugar and dairy may worsen acne in some individuals.',
          'Vitamin C is essential for collagen production — found in citrus fruits and peppers.',
          'Zinc (in pumpkin seeds, beef) helps with wound healing and acne control.',
          'A balanced, whole-food diet is one of the best long-term skin care strategies.',
        ],
      ),
      _Article(
        title: 'Hydration & Skin',
        summary: 'The role of water in maintaining healthy, glowing skin.',
        readTime: '3 min',
        icon: Icons.local_drink_rounded,
        color: Color(0xFF1B5E20),
        content: [
          'Drink at least 8 glasses (2 liters) of water daily for optimal skin hydration.',
          'Dehydrated skin appears dull, feels tight, and shows fine lines more prominently.',
          'Herbal teas and water-rich fruits and vegetables also count toward hydration.',
          'Limit caffeine and alcohol — both dehydrate the skin and worsen dullness.',
          'A humidifier in dry environments helps maintain skin\'s moisture barrier.',
          'Internal hydration works best when combined with topical moisturizers.',
        ],
      ),
      _Article(
        title: 'Sleep & Stress Management',
        summary: 'Why rest and mental health are skin care essentials.',
        readTime: '4 min',
        icon: Icons.nightlight_round,
        color: Color(0xFF1B5E20),
        content: [
          'Skin repairs and regenerates primarily during deep sleep (7–9 hours recommended).',
          'Chronic sleep deprivation increases cortisol, which breaks down collagen.',
          'Stress triggers the release of cortisol, which increases oil production and acne.',
          'Mindfulness, yoga, and regular exercise can significantly reduce stress levels.',
          'Change pillowcases at least weekly — they accumulate bacteria and oils.',
          'Evening skin care routines can double as a relaxation ritual to improve sleep quality.',
        ],
      ),
    ],
  ),
  _Category(
    name: 'When to See a Doctor',
    icon: Icons.local_hospital_rounded,
    color: Color(0xFF6A1B9A),
    articles: [
      _Article(
        title: 'Warning Signs to Watch',
        summary: 'Symptoms that require immediate medical attention.',
        readTime: '3 min',
        icon: Icons.report_problem_rounded,
        color: Color(0xFF6A1B9A),
        content: [
          'Any mole or lesion that changes rapidly in size, shape, or color.',
          'Skin sores that do not heal within 2–3 weeks.',
          'Unusual bleeding, oozing, or crusting from a skin lesion.',
          'Widespread rash accompanied by fever, joint pain, or difficulty breathing.',
          'Sudden onset of hives or severe allergic skin reaction (seek emergency care).',
          'Persistent itching or discomfort that disrupts daily life or sleep.',
        ],
      ),
      _Article(
        title: 'Preparing for Your Appointment',
        summary: 'How to make the most of your dermatology visit.',
        readTime: '3 min',
        icon: Icons.event_note_rounded,
        color: Color(0xFF6A1B9A),
        content: [
          'Document when symptoms first appeared and any changes you have noticed.',
          'Take clear photographs of affected areas in good lighting before your visit.',
          'List all medications, supplements, and skin care products you currently use.',
          'Note any family history of skin conditions, especially skin cancer.',
          'Write down your questions in advance so you don\'t forget during the appointment.',
          'Bring the results from this app — the AI analysis can help guide the conversation.',
        ],
      ),
    ],
  ),
];

// ─────────────────────────────────────────────────────────────────────────────
//  Main Screen
// ─────────────────────────────────────────────────────────────────────────────
class EducationScreen extends StatefulWidget {
  const EducationScreen({super.key});
  @override
  State<EducationScreen> createState() => _EducationScreenState();
}

class _EducationScreenState extends State<EducationScreen> {
  int _selectedCategory = 0;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;
    final cat = _categories[_selectedCategory];

    return Scaffold(
      backgroundColor: cs.surface,
      appBar: AppBar(
        title: Text('Educational Resources',
            style: tt.titleLarge?.copyWith(fontWeight: FontWeight.w700)),
      ),
      body: Column(children: [

        // ── Category chips ──────────────────────────────────────────────────
        SizedBox(
          height: 52,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            itemCount: _categories.length,
            separatorBuilder: (_, __) => const SizedBox(width: 8),
            itemBuilder: (_, i) {
              final c = _categories[i];
              final selected = i == _selectedCategory;
              return GestureDetector(
                onTap: () => setState(() => _selectedCategory = i),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  padding: const EdgeInsets.symmetric(
                      horizontal: 14, vertical: 6),
                  decoration: BoxDecoration(
                    color: selected ? c.color : c.color.withOpacity(0.08),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(
                        color: selected
                            ? c.color : c.color.withOpacity(0.3)),
                  ),
                  child: Row(mainAxisSize: MainAxisSize.min, children: [
                    Icon(c.icon, size: 14,
                        color: selected ? Colors.white : c.color),
                    const SizedBox(width: 6),
                    Text(c.name,
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: selected ? Colors.white : c.color,
                        )),
                  ]),
                ),
              );
            },
          ),
        ),

        // ── Article list ────────────────────────────────────────────────────
        Expanded(
          child: ListView.builder(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
            itemCount: cat.articles.length,
            itemBuilder: (_, i) => _ArticleCard(
              article: cat.articles[i],
              onTap: () => _openArticle(context, cat.articles[i]),
            ),
          ),
        ),
      ]),
    );
  }

  void _openArticle(BuildContext context, _Article article) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => _ArticleDetailScreen(article: article),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
//  Article card
// ─────────────────────────────────────────────────────────────────────────────
class _ArticleCard extends StatelessWidget {
  final _Article article;
  final VoidCallback onTap;
  const _ArticleCard({required this.article, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final tt = Theme.of(context).textTheme;
    final cs = Theme.of(context).colorScheme;

    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: cs.surfaceContainerLow,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: cs.outline.withOpacity(0.15)),
        ),
        child: Row(children: [
          // Icon
          Container(
            width: 48, height: 48,
            decoration: BoxDecoration(
              color: article.color.withOpacity(0.10),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(article.icon, color: article.color, size: 24),
          ),
          const SizedBox(width: 14),
          // Text
          Expanded(child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(article.title,
                  style: tt.titleSmall?.copyWith(
                      fontWeight: FontWeight.w700)),
              const SizedBox(height: 4),
              Text(article.summary,
                  style: tt.bodySmall?.copyWith(
                      color: cs.onSurfaceVariant, height: 1.4),
                  maxLines: 2, overflow: TextOverflow.ellipsis),
              const SizedBox(height: 8),
              Row(children: [
                Icon(Icons.schedule_rounded,
                    size: 12, color: cs.onSurfaceVariant),
                const SizedBox(width: 4),
                Text(article.readTime,
                    style: tt.labelSmall?.copyWith(
                        color: cs.onSurfaceVariant)),
              ]),
            ],
          )),
          Icon(Icons.chevron_right_rounded,
              color: cs.onSurfaceVariant, size: 20),
        ]),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
//  Article detail screen
// ─────────────────────────────────────────────────────────────────────────────
class _ArticleDetailScreen extends StatelessWidget {
  final _Article article;
  const _ArticleDetailScreen({required this.article});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;

    return Scaffold(
      backgroundColor: cs.surface,
      appBar: AppBar(
        title: Text(article.title,
            style: tt.titleMedium?.copyWith(fontWeight: FontWeight.w700)),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [

          // Hero header
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: article.color.withOpacity(0.08),
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: article.color.withOpacity(0.2)),
            ),
            child: Row(children: [
              Container(
                width: 56, height: 56,
                decoration: BoxDecoration(
                  color: article.color.withOpacity(0.12),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Icon(article.icon, color: article.color, size: 30),
              ),
              const SizedBox(width: 16),
              Expanded(child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(article.title,
                      style: tt.titleMedium?.copyWith(
                          fontWeight: FontWeight.w800,
                          color: article.color)),
                  const SizedBox(height: 4),
                  Row(children: [
                    Icon(Icons.schedule_rounded,
                        size: 13, color: cs.onSurfaceVariant),
                    const SizedBox(width: 4),
                    Text('${article.readTime} read',
                        style: tt.labelSmall?.copyWith(
                            color: cs.onSurfaceVariant)),
                  ]),
                ],
              )),
            ]),
          ),

          const SizedBox(height: 24),

          Text('Key Points',
              style: tt.titleSmall?.copyWith(fontWeight: FontWeight.w700)),
          const SizedBox(height: 14),

          // Content points
          ...article.content.asMap().entries.map((e) {
            final idx   = e.key;
            final point = e.value;
            return Container(
              margin: const EdgeInsets.only(bottom: 12),
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: cs.surfaceContainerLow,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: cs.outline.withOpacity(0.12)),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: 26, height: 26,
                    decoration: BoxDecoration(
                      color: article.color.withOpacity(0.12),
                      shape: BoxShape.circle,
                    ),
                    child: Center(
                      child: Text('${idx + 1}',
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w800,
                            color: article.color,
                          )),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(point,
                        style: tt.bodyMedium?.copyWith(height: 1.55)),
                  ),
                ],
              ),
            );
          }),

          const SizedBox(height: 20),

          // Disclaimer
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: cs.surfaceContainerLow,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: cs.outline.withOpacity(0.25)),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(Icons.info_outline_rounded,
                    color: cs.onSurfaceVariant, size: 18),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    'This content is for educational purposes only and '
                        'does not constitute medical advice. Always consult a '
                        'qualified dermatologist for diagnosis and treatment.',
                    style: tt.bodySmall?.copyWith(
                        color: cs.onSurfaceVariant, height: 1.5),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
        ]),
      ),
    );
  }
}