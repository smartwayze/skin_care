import 'package:skin_care/models/disease_record.dart';

class RuleBot {
  static String reply(String query, List<DiseaseRecord> diseaseRows) {
    final lower = query.toLowerCase();
    final terms = lower.split(RegExp(r'\s+')).where((e) => e.length > 2).toList();
    DiseaseRecord? best;
    var bestScore = 0;

    for (final row in diseaseRows) {
      final haystack = '${row.disease} ${row.symptoms} ${row.precautions}'.toLowerCase();
      var score = 0;
      for (final term in terms) {
        if (haystack.contains(term)) score++;
      }
      if (score > bestScore) {
        bestScore = score;
        best = row;
      }
    }

    if (best != null && bestScore > 0) {
      return 'Possible match: ${best.disease.isEmpty ? "Unspecified condition" : best.disease}. '
          'Symptoms noted: ${best.symptoms.isEmpty ? "Not listed" : best.symptoms}. '
          'Precaution: ${best.precautions.isEmpty ? "Please consult a dermatologist." : best.precautions}';
    }

    if (lower.contains('acne')) {
      return 'For acne, use non-comedogenic cleanser, avoid squeezing, and apply sunscreen daily.';
    }
    if (lower.contains('allergy')) {
      return 'For possible allergy, stop recent products and patch-test before reusing.';
    }
    return 'I could not find a strong dataset match. Track symptoms and consult a dermatologist if it persists beyond 3-5 days.';
  }
}
