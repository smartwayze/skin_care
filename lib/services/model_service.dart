import 'dart:convert';
import 'dart:typed_data';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:tflite_flutter/tflite_flutter.dart';
import 'package:image/image.dart' as img;

// ─────────────────────────────────────────────────────────────────────────────
//  Custom Exceptions
// ─────────────────────────────────────────────────────────────────────────────
class NotSkinImageException implements Exception {
  final String message;
  const NotSkinImageException(
      [this.message = 'No skin detected. Please provide a clear photo of skin.']);
  @override
  String toString() => message;
}

class HealthySkinException implements Exception {
  const HealthySkinException();
  @override
  String toString() => 'Skin appears healthy. No disease detected.';
}

// ─────────────────────────────────────────────────────────────────────────────
//  PredictionResult
// ─────────────────────────────────────────────────────────────────────────────
class PredictionResult {
  final int classIndex;
  final double confidence;
  final List<double> probs;
  final String label;
  final bool isMalignant;

  String get confidencePercent => '${(confidence * 100).toStringAsFixed(1)}%';

  static const Set<int> _malignantClasses = {1, 13, 14, 21};

  static const Map<int, String> humanLabels = {
    0:  'Acne & Rosacea',
    1:  'Actinic Keratosis / Basal Cell Carcinoma',
    2:  'Atopic Dermatitis',
    3:  'Bullous Disease',
    4:  'Cellulitis / Bacterial Infection',
    5:  'Eczema',
    6:  'Exanthems & Drug Eruptions',
    7:  'Hair Loss / Alopecia',
    8:  'Herpes / HPV / STDs',
    9:  'Level 0',
    10: 'Level 1',
    11: 'Level 2',
    12: 'Pigmentation Disorder',
    13: 'Lupus / Connective Tissue Disease',
    14: 'Melanoma / Skin Cancer / Moles',
    15: 'Nail Fungus / Nail Disease',
    16: 'Poison Ivy / Contact Dermatitis',
    17: 'Processed Image',
    18: 'Psoriasis / Lichen Planus',
    19: 'Scabies / Lyme / Infestations',
    20: 'Seborrheic Keratosis / Benign Tumors',
    21: 'Systemic Disease',
    22: 'Tinea / Ringworm / Fungal Infection',
    23: 'Urticaria / Hives',
    24: 'Vascular Tumors',
    25: 'Vasculitis',
    26: 'Warts / Molluscum / Viral Infections',
  };

  const PredictionResult({
    required this.classIndex,
    required this.confidence,
    required this.probs,
    required this.label,
    required this.isMalignant,
  });
}

// ─────────────────────────────────────────────────────────────────────────────
//  ModelService
// ─────────────────────────────────────────────────────────────────────────────
class ModelService {
  ModelService._();
  static final ModelService instance = ModelService._();

  Interpreter?   _interpreter;
  List<dynamic>? _cosmeticsData;

  bool    _isReady   = false;
  bool    _isLoading = false;
  String? _loadError;

  bool    get isReady   => _isReady;
  String? get loadError => _loadError;

  // ── Initialize ─────────────────────────────────────────────────────────────
  Future<void> initialize() async {
    if (_isLoading || _isReady) return;
    _isLoading = true;
    try {
      await _loadModel();
      await _loadCosmetics();
      if (_interpreter != null) {
        _isReady = true;
        debugPrint('✅ ModelService ready');
      } else {
        _loadError = 'Model failed to load';
      }
    } catch (e) {
      _loadError = e.toString();
      debugPrint('❌ ModelService error: $e');
    } finally {
      _isLoading = false;
    }
  }

  Future<void> _loadModel() async {
    const paths = [
      'assets/models/skin_int8_flutter.tflite',
      'assets/skin_int8_flutter.tflite',
    ];
    for (final path in paths) {
      try {
        final data  = await rootBundle.load(path);
        final bytes = Uint8List.view(data.buffer);
        _interpreter = await Interpreter.fromBuffer(bytes);
        _interpreter!.allocateTensors();
        debugPrint('✅ Loaded: $path');
        debugPrint('📐 INPUT  type=${_interpreter!.getInputTensor(0).type}  shape=${_interpreter!.getInputTensor(0).shape}');
        debugPrint('📐 OUTPUT type=${_interpreter!.getOutputTensor(0).type}  shape=${_interpreter!.getOutputTensor(0).shape}');
        return;
      } catch (e) {
        debugPrint('❌ $path → $e');
      }
    }
  }

  Future<void> _loadCosmetics() async {
    try {
      final raw = await rootBundle.loadString('assets/data/cosmetics.json');
      _cosmeticsData = jsonDecode(raw) as List<dynamic>;
      debugPrint('✅ Cosmetics: ${_cosmeticsData!.length} items');
    } catch (e) {
      debugPrint('⚠️ cosmetics.json not found: $e');
      _cosmeticsData = [];
    }
  }

  Future<bool> waitUntilReady({int timeoutSeconds = 25}) async {
    final deadline = DateTime.now().add(Duration(seconds: timeoutSeconds));
    while (!_isReady && _loadError == null) {
      if (DateTime.now().isAfter(deadline)) return false;
      await Future.delayed(const Duration(milliseconds: 300));
    }
    return _isReady;
  }

  // ── Skin Validation ────────────────────────────────────────────────────────
  // Only blocks clearly non-skin images (shoes, paper, wire, objects).
  // Accepts all real skin photos including diseased, dark, inflamed skin.
  ({bool isSkin, double skinRatio, double colorScore})
  _analyzeSkin(img.Image image) {
    int skinPixels = 0;
    int total      = 0;
    int skinHue    = 0;
    int otherHue   = 0;
    final hueBuckets = List<int>.filled(36, 0);

    for (int y = 0; y < 224; y += 2) {
      for (int x = 0; x < 224; x += 2) {
        final p = image.getPixel(x, y);
        final r = p.r / 255.0;
        final g = p.g / 255.0;
        final b = p.b / 255.0;

        final maxC  = r > g ? (r > b ? r : b) : (g > b ? g : b);
        final minC  = r < g ? (r < b ? r : b) : (g < b ? g : b);
        final delta = maxC - minC;
        final sat   = maxC > 0 ? delta / maxC : 0.0;
        final lum   = (r + g + b) / 3.0;

        // Light/medium skin
        final isLight = r > 0.35 && g > 0.18 && b > 0.08
            && r > g && r > b
            && delta > 0.05 && sat < 0.60
            && lum > 0.25 && lum < 0.92;

        // Dark/deep skin
        final isDark = r > 0.18 && g > 0.10 && b > 0.05
            && r > b && r >= g
            && delta > 0.03
            && lum > 0.08 && lum < 0.55;

        // Inflamed/red lesion (acne, psoriasis, eczema, rosacea)
        final isRed = r > 0.45 && r > g * 1.10 && r > b * 1.15
            && sat > 0.15 && sat < 0.85
            && lum > 0.18;

        final valid = lum > 0.05 && lum < 0.92;

        if ((isLight || isDark || isRed) && valid) skinPixels++;

        if (delta > 0.02) {
          double hue = 0;
          if (maxC == r)      hue = ((g - b) / delta) % 6;
          else if (maxC == g) hue = (b - r) / delta + 2;
          else                hue = (r - g) / delta + 4;
          hue = (hue / 6.0) * 360.0;
          if (hue < 0) hue += 360;
          hueBuckets[((hue / 10).toInt()).clamp(0, 35)]++;
        }

        total++;
      }
    }

    if (total == 0) return (isSkin: false, skinRatio: 0, colorScore: 0);

    final skinRatio = skinPixels / total;

    for (int i = 0; i < 36; i++) {
      final hue = i * 10.0;
      if ((hue >= 0 && hue <= 50) || hue >= 330) {
        skinHue  += hueBuckets[i];
      } else {
        otherHue += hueBuckets[i];
      }
    }
    final chromatic  = skinHue + otherHue;
    final colorScore = chromatic > 0 ? skinHue / chromatic : 0.0;

    debugPrint('🔎 skinRatio=${skinRatio.toStringAsFixed(3)}  colorScore=${colorScore.toStringAsFixed(3)}');

    // Relaxed thresholds — only block obvious non-skin
    // skinRatio >= 0.05 AND colorScore >= 0.25
    final isSkin = skinRatio >= 0.05 && colorScore >= 0.25;
    return (isSkin: isSkin, skinRatio: skinRatio, colorScore: colorScore);
  }

  // ── Predict ────────────────────────────────────────────────────────────────
  Future<PredictionResult> predict(Uint8List imageBytes) async {
    if (_interpreter == null) {
      throw Exception('Model not loaded. Error: $_loadError');
    }

    final decoded = img.decodeImage(imageBytes);
    if (decoded == null) throw Exception('Could not decode image');
    final resized = img.copyResize(decoded, width: 224, height: 224);

    // Step 1: Validate skin
    final skinInfo = _analyzeSkin(resized);
    if (!skinInfo.isSkin) throw const NotSkinImageException();

    // Step 2: Build input [1][224][224][3] float32
    final inputFlat = Float32List(224 * 224 * 3);
    int idx = 0;
    for (int y = 0; y < 224; y++) {
      for (int x = 0; x < 224; x++) {
        final p = resized.getPixel(x, y);
        inputFlat[idx++] = p.r.toDouble() / 255.0;
        inputFlat[idx++] = p.g.toDouble() / 255.0;
        inputFlat[idx++] = p.b.toDouble() / 255.0;
      }
    }

    final input = List.generate(
      1, (_) => List.generate(
      224, (y) => List.generate(
      224, (x) => [
      inputFlat[(y * 224 + x) * 3 + 0],
      inputFlat[(y * 224 + x) * 3 + 1],
      inputFlat[(y * 224 + x) * 3 + 2],
    ],
    ),
    ),
    );

    // Step 3: Run inference
    final output = List.generate(1, (_) => List<double>.filled(27, 0.0));
    try {
      _interpreter!.run(input, output);
    } catch (e) {
      debugPrint('❌ TFLite inference error: $e');
      throw Exception('Model inference failed: $e');
    }

    final scores = List<double>.from(output[0]);

    // Debug: print all scores
    final sorted = List.generate(scores.length, (i) => i)
      ..sort((a, b) => scores[b].compareTo(scores[a]));
    for (final i in sorted.take(5)) {
      debugPrint('  📊 [$i] ${PredictionResult.humanLabels[i]}: ${scores[i].toStringAsFixed(4)}');
    }

    // Find best and second-best
    int best = 0;
    for (int i = 1; i < scores.length; i++) {
      if (scores[i] > scores[best]) best = i;
    }
    int second = best == 0 ? 1 : 0;
    for (int i = 0; i < scores.length; i++) {
      if (i == best) continue;
      if (scores[i] > scores[second]) second = i;
    }

    final topScore = scores[best];
    final margin   = topScore - scores[second];

    debugPrint('🔍 Class=$best  label=${PredictionResult.humanLabels[best]}  '
        'score=${topScore.toStringAsFixed(4)}  margin=${margin.toStringAsFixed(4)}');

    // Step 4: Healthy skin detection
    // ONLY mark healthy if model explicitly picks a non-disease class
    // AND margin is very low (uncertain)
    // Do NOT use topScore threshold — model scores are naturally low (int8)
    const nonDiseaseClasses = {9, 10, 11, 17};
    if (nonDiseaseClasses.contains(best) && margin < 0.10) {
      throw const HealthySkinException();
    }

    // If ALL scores are nearly equal (uniform = model confused) → healthy
    // Uniform means max - min < 0.05 across all scores
    final minScore = scores.reduce((a, b) => a < b ? a : b);
    if ((topScore - minScore) < 0.05) {
      throw const HealthySkinException();
    }

    return PredictionResult(
      classIndex:  best,
      confidence:  topScore,
      probs:       scores,
      label:       PredictionResult.humanLabels[best] ?? 'Unknown',
      isMalignant: PredictionResult._malignantClasses.contains(best),
    );
  }

  // ── Disease → Product Mapping ──────────────────────────────────────────────
  static const Map<int, (String, List<String>)> _diseaseProductMap = {
    0:  ('0', ['Cleanser','Treatment','Moisturizer','Face Mask','Sun protect']),
    1:  ('1', ['Sun protect','Moisturizer','Treatment','Cleanser','Eye cream']),
    2:  ('0', ['Moisturizer','Cleanser','Treatment','Face Mask','Eye cream']),
    3:  ('0', ['Moisturizer','Cleanser','Treatment','Face Mask','Sun protect']),
    4:  ('0', ['Cleanser','Treatment','Moisturizer','Sun protect','Face Mask']),
    5:  ('0', ['Moisturizer','Treatment','Cleanser','Face Mask','Eye cream']),
    6:  ('0', ['Treatment','Moisturizer','Cleanser','Face Mask','Sun protect']),
    7:  ('1', ['Treatment','Cleanser','Moisturizer','Eye cream','Sun protect']),
    8:  ('0', ['Treatment','Cleanser','Moisturizer','Sun protect','Face Mask']),
    9:  ('1', ['Moisturizer','Cleanser','Treatment','Face Mask','Sun protect']),
    10: ('1', ['Moisturizer','Cleanser','Treatment','Face Mask','Sun protect']),
    11: ('1', ['Moisturizer','Cleanser','Treatment','Face Mask','Sun protect']),
    12: ('1', ['Treatment','Sun protect','Moisturizer','Cleanser','Face Mask']),
    13: ('0', ['Sun protect','Moisturizer','Treatment','Cleanser','Eye cream']),
    14: ('1', ['Sun protect','Treatment','Moisturizer','Cleanser','Eye cream']),
    15: ('0', ['Treatment','Cleanser','Moisturizer','Sun protect','Face Mask']),
    16: ('0', ['Treatment','Moisturizer','Cleanser','Face Mask','Sun protect']),
    17: ('1', ['Moisturizer','Cleanser','Treatment','Face Mask','Sun protect']),
    18: ('0', ['Treatment','Moisturizer','Cleanser','Face Mask','Sun protect']),
    19: ('0', ['Treatment','Cleanser','Moisturizer','Sun protect','Face Mask']),
    20: ('1', ['Treatment','Moisturizer','Cleanser','Face Mask','Sun protect']),
    21: ('0', ['Moisturizer','Sun protect','Treatment','Cleanser','Eye cream']),
    22: ('0', ['Treatment','Cleanser','Moisturizer','Face Mask','Sun protect']),
    23: ('0', ['Treatment','Moisturizer','Cleanser','Sun protect','Face Mask']),
    24: ('1', ['Sun protect','Moisturizer','Treatment','Cleanser','Eye cream']),
    25: ('0', ['Moisturizer','Treatment','Cleanser','Sun protect','Face Mask']),
    26: ('0', ['Treatment','Cleanser','Moisturizer','Face Mask','Sun protect']),
  };

  List<({String productName, String brand, String category})>
  getCosmetics(int diseaseClassIndex) {
    if (_cosmeticsData == null || _cosmeticsData!.isEmpty) return [];
    final mapping = _diseaseProductMap[diseaseClassIndex];
    if (mapping == null) return [];

    final skinType   = mapping.$1;
    final categories = mapping.$2;
    final result = <({String productName, String brand, String category})>[];

    for (final category in categories) {
      for (final item in _cosmeticsData!) {
        if (item['skin_type']?.toString() != skinType) continue;
        if (item['product_name']?.toString() != category) continue;
        final brand = (item['brand'] ?? 'Unknown').toString();
        if (brand.isEmpty) continue;
        result.add((productName: category, brand: brand, category: category));
        break;
      }
      if (result.length >= 5) break;
    }
    return result;
  }
}