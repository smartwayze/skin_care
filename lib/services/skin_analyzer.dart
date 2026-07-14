import 'dart:io';
import 'dart:math';

import 'package:image/image.dart' as img;
import 'package:skin_care/core/constants/app_paths.dart';
import 'package:skin_care/models/skin_prediction.dart';
import 'package:tflite_flutter/tflite_flutter.dart';

class SkinAnalyzer {
  static Interpreter? _interpreter;
  static List<int>? _inputShape;
  static List<int>? _outputShape;

  static const Map<String, String> _labelMap = {
    'nv': 'Melanocytic nevi (common mole)',
    'mel': 'Melanoma (urgent dermatologist review recommended)',
    'bkl': 'Benign keratosis-like lesion',
    'bcc': 'Basal cell carcinoma pattern',
    'akiec': 'Actinic keratoses / intraepithelial carcinoma pattern',
    'vasc': 'Vascular lesion pattern',
    'df': 'Dermatofibroma pattern',
    'normal': 'No major issue detected',
  };

  static const List<String> _fallbackOrder = [
    'nv',
    'mel',
    'bkl',
    'bcc',
    'akiec',
    'vasc',
    'df',
  ];

  static Future<SkinPrediction> predict(File imageFile) async {
    try {
      _interpreter ??= await Interpreter.fromAsset(AppPaths.modelPath);
      _inputShape ??= _interpreter!.getInputTensor(0).shape;
      _outputShape ??= _interpreter!.getOutputTensor(0).shape;

      final input = await _preprocess(imageFile.path, _inputShape!);
      final output = _createOutputBuffer(_outputShape!);
      _interpreter!.run(input, output);
      final scores = _flattenOutput(output);
      if (scores.isEmpty) {
        return const SkinPrediction(key: 'normal', label: 'No major issue detected', confidence: 0.0);
      }

      var bestIndex = 0;
      for (var i = 1; i < scores.length; i++) {
        if (scores[i] > scores[bestIndex]) bestIndex = i;
      }
      final probs = _softmax(scores);
      final confidence = probs[bestIndex];
      final key = bestIndex < _fallbackOrder.length ? _fallbackOrder[bestIndex] : 'normal';
      final label = _labelMap[key] ?? _labelMap['normal']!;
      return SkinPrediction(key: key, label: label, confidence: confidence);
    } catch (_) {
      return const SkinPrediction(
        key: 'normal',
        label: 'Model unavailable. Please verify model path and tensor shapes.',
        confidence: 0.0,
      );
    }
  }

  static Future<List<List<List<List<double>>>>> _preprocess(String path, List<int> shape) async {
    final bytes = await File(path).readAsBytes();
    final decoded = img.decodeImage(bytes);
    if (decoded == null) throw Exception('Invalid image');
    final h = shape.length > 1 ? shape[1] : 224;
    final w = shape.length > 2 ? shape[2] : 224;
    final resized = img.copyResize(decoded, width: w, height: h);
    return List.generate(
      1,
      (_) => List.generate(
        h,
        (y) => List.generate(
          w,
          (x) {
            final pixel = resized.getPixel(x, y);
            return [pixel.r / 255.0, pixel.g / 255.0, pixel.b / 255.0];
          },
        ),
      ),
    );
  }

  static dynamic _createOutputBuffer(List<int> shape) {
    if (shape.length == 2) return [List<double>.filled(shape[1], 0)];
    return [List<double>.filled(7, 0)];
  }

  static List<double> _flattenOutput(dynamic output) {
    if (output is List && output.isNotEmpty) {
      final first = output.first;
      if (first is List) return first.whereType<num>().map((e) => e.toDouble()).toList();
    }
    return <double>[];
  }

  static List<double> _softmax(List<double> logits) {
    final maxLogit = logits.reduce(max);
    final exps = logits.map((e) => exp(e - maxLogit)).toList();
    final sumExp = exps.fold<double>(0, (a, b) => a + b);
    if (sumExp == 0) return List<double>.filled(logits.length, 0);
    return exps.map((e) => e / sumExp).toList();
  }
}
