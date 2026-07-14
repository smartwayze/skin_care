import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:skin_care/models/cosmetic_record.dart';
import 'package:skin_care/models/disease_record.dart';

class DataLoader {
  static Future<dynamic> loadDynamic(String filePath) async {
    try {
      final raw = await rootBundle.loadString(filePath);
      return jsonDecode(raw);
    } catch (_) {
      return {};
    }
  }

  static String mapSkinTypeToCode(String skinType) {
    switch (skinType.toLowerCase()) {
      case 'dry':
        return '1';
      case 'oily':
        return '0';
      case 'combination':
        return '2';
      case 'sensitive':
        return '3';
      case 'normal':
        return '4';
      default:
        return '-1';
    }
  }

  static Future<List<DiseaseRecord>> loadDiseases(String filePath) async {
    final data = await loadDynamic(filePath);
    if (data is! List) return [];
    final rows = <DiseaseRecord>[];
    for (final item in data) {
      if (item is! Map) continue;
      final disease = (item['disease'] ?? '').toString().trim();
      final symptoms = (item['symptoms'] ?? '').toString().trim();
      final precautions = (item['precautions'] ?? '').toString().trim();
      if (disease.isEmpty && symptoms.isEmpty && precautions.isEmpty) continue;
      rows.add(
        DiseaseRecord(
          disease: disease,
          symptoms: symptoms,
          precautions: precautions,
        ),
      );
      if (rows.length >= 5000) break;
    }
    return rows;
  }

  static Future<List<CosmeticRecord>> loadCosmetics(String filePath) async {
    final data = await loadDynamic(filePath);
    if (data is! List) return [];
    final rows = <CosmeticRecord>[];
    for (final item in data) {
      if (item is! Map) continue;
      rows.add(
        CosmeticRecord(
          productName: (item['product_name'] ?? 'Unknown Product').toString(),
          brand: (item['brand'] ?? 'Unknown Brand').toString(),
          skinType: (item['skin_type'] ?? '-1').toString(),
          ingredients: (item['ingredients'] ?? '').toString(),
        ),
      );
      if (rows.length >= 1200) break;
    }
    return rows;
  }
}
