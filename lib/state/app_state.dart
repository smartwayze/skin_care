import 'dart:convert';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_database/firebase_database.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

// ─────────────────────────────────────────────────────────────────────────────
//  HistoryEntry
// ─────────────────────────────────────────────────────────────────────────────
class HistoryEntry {
  final String id;
  final DateTime date;
  final String label;
  final bool isMalignant;
  final double confidence;
  final List<double> probs;
  final String? imagePath;

  const HistoryEntry({
    required this.id,
    required this.date,
    required this.label,
    required this.isMalignant,
    required this.confidence,
    required this.probs,
    this.imagePath,
  });

  String get confidencePercent => '${(confidence * 100).toStringAsFixed(1)}%';

  String get formattedDate {
    const months = [
      'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
      'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'
    ];
    final h = date.hour.toString().padLeft(2, '0');
    final m = date.minute.toString().padLeft(2, '0');
    return '${date.day} ${months[date.month - 1]} ${date.year}  $h:$m';
  }

  // Realtime Database format
  Map<String, dynamic> toRtdb() => {
    'date': date.millisecondsSinceEpoch,
    'label': label,
    'isMalignant': isMalignant,
    'confidence': confidence,
    'probs': probs,
    'imagePath': imagePath ?? '',
  };

  factory HistoryEntry.fromRtdb(String id, Map<dynamic, dynamic> d) =>
      HistoryEntry(
        id: id,
        date: DateTime.fromMillisecondsSinceEpoch(d['date'] as int),
        label: d['label'] as String,
        isMalignant: d['isMalignant'] as bool,
        confidence: (d['confidence'] as num).toDouble(),
        probs: (d['probs'] as List).map((v) => (v as num).toDouble()).toList(),
        imagePath: (d['imagePath'] as String?)?.isNotEmpty == true
            ? d['imagePath'] as String
            : null,
      );

  // Local SharedPreferences fallback
  Map<String, dynamic> toJson() => {
    'id': id,
    'date': date.toIso8601String(),
    'label': label,
    'isMalignant': isMalignant,
    'confidence': confidence,
    'probs': probs,
    'imagePath': imagePath,
  };

  factory HistoryEntry.fromJson(Map<String, dynamic> j) => HistoryEntry(
    id: j['id'] as String,
    date: DateTime.parse(j['date'] as String),
    label: j['label'] as String,
    isMalignant: j['isMalignant'] as bool,
    confidence: (j['confidence'] as num).toDouble(),
    probs:
    (j['probs'] as List).map((v) => (v as num).toDouble()).toList(),
    imagePath: j['imagePath'] as String?,
  );
}

// ─────────────────────────────────────────────────────────────────────────────
//  AppState
// ─────────────────────────────────────────────────────────────────────────────
class AppState extends ChangeNotifier {
  static const _kThemeMode    = 'themeMode';
  static const _kPaletteIndex = 'paletteIndex';
  static const _kUserName     = 'userName';
  static const _kSkinType     = 'skinType';
  static const _kLocalHistory = 'skin_history_v1';
  static const _kProfileDone  = 'profileComplete'; // ← NEW

  // ── State ──────────────────────────────────────────────────────────────────
  ThemeMode themeMode       = ThemeMode.system;
  int       paletteIndex    = 0;
  bool      isAuthenticated = false;
  String    userName        = '';
  String    skinType        = '';

  // ── Profile completion flag ───────────────────────────────────────────────
  bool _profileComplete = false;
  bool get profileComplete => _profileComplete;

  final List<HistoryEntry> _history = [];
  List<HistoryEntry> get history => List.unmodifiable(_history);

  bool _historyLoading = false;
  bool get historyLoading => _historyLoading;

  // ── Realtime Database refs ────────────────────────────────────────────────
  DatabaseReference? get _historyRef {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null) return null;
    return FirebaseDatabase.instance.ref('users/$uid/history');
  }

  DatabaseReference? get _userRef {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null) return null;
    return FirebaseDatabase.instance.ref('users/$uid');
  }

  // ── Load preferences ───────────────────────────────────────────────────────
  Future<void> loadPreferences() async {
    final prefs = await SharedPreferences.getInstance();

    themeMode    = ThemeMode.values[prefs.getInt(_kThemeMode) ?? ThemeMode.system.index];
    paletteIndex = prefs.getInt(_kPaletteIndex) ?? 0;
    skinType     = prefs.getString(_kSkinType) ?? '';
    userName     = _getAuthDisplayName() ?? prefs.getString(_kUserName) ?? '';

    // ── Check local flag first (fast) ────────────────────────────────────────
    _profileComplete = prefs.getBool(_kProfileDone) ?? false;

    // ── If not locally complete, verify against Firebase RTDB ────────────────
    // This handles reinstalls / new devices for existing registered users
    if (!_profileComplete) {
      try {
        final snap = await _userRef?.child('skinType').get();
        if (snap != null &&
            snap.exists &&
            (snap.value as String?)?.isNotEmpty == true) {
          _profileComplete = true;
          skinType = snap.value as String;

          // Also pull name from RTDB if available
          final nameSnap = await _userRef?.child('name').get();
          if (nameSnap != null &&
              nameSnap.exists &&
              (nameSnap.value as String?)?.isNotEmpty == true) {
            userName = nameSnap.value as String;
          }

          // Cache locally so next launch is instant
          await prefs.setBool(_kProfileDone, true);
          await prefs.setString(_kSkinType, skinType);
          await prefs.setString(_kUserName, userName);
        }
      } catch (e) {
        debugPrint('AppState.loadPreferences RTDB check error: $e');
      }
    }

    notifyListeners();
    _loadHistory();
  }

  // ── Auth display name (extracted from email prefix) ───────────────────────
  String? _getAuthDisplayName() {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return null;
    if (user.displayName != null && user.displayName!.trim().isNotEmpty) {
      return user.displayName!.trim();
    }
    if (user.email != null && user.email!.isNotEmpty) {
      final prefix = user.email!.split('@').first;
      return prefix
          .replaceAll('.', ' ')
          .replaceAll('_', ' ')
          .split(' ')
          .map((w) =>
      w.isEmpty ? '' : '${w[0].toUpperCase()}${w.substring(1)}')
          .join(' ');
    }
    return null;
  }

  // ── Load history from Realtime Database ───────────────────────────────────
  Future<void> _loadHistory() async {
    _historyLoading = true;
    notifyListeners();

    try {
      final ref = _historyRef;
      if (ref != null) {
        final snap = await ref.orderByChild('date').get();
        if (snap.exists && snap.value != null) {
          final data = Map<dynamic, dynamic>.from(snap.value as Map);
          _history
            ..clear()
            ..addAll(data.entries.map((e) => HistoryEntry.fromRtdb(
                e.key.toString(),
                Map<dynamic, dynamic>.from(e.value as Map))));
          // newest first
          _history.sort((a, b) => b.date.compareTo(a.date));
        } else {
          _history.clear();
        }
      } else {
        await _loadLocalHistory();
      }
    } catch (e) {
      debugPrint('AppState._loadHistory error: $e');
      await _loadLocalHistory();
    }

    _historyLoading = false;
    notifyListeners();
  }

  Future<void> _loadLocalHistory() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw   = prefs.getString(_kLocalHistory);
      if (raw == null) return;
      final list = jsonDecode(raw) as List;
      _history
        ..clear()
        ..addAll(
            list.map((e) => HistoryEntry.fromJson(e as Map<String, dynamic>)));
      _history.sort((a, b) => b.date.compareTo(a.date));
    } catch (e) {
      debugPrint('AppState._loadLocalHistory error: $e');
    }
  }

  // ── Add entry ──────────────────────────────────────────────────────────────
  Future<void> addEntry(HistoryEntry entry) async {
    _history.insert(0, entry);
    notifyListeners();

    try {
      await _historyRef?.child(entry.id).set(entry.toRtdb());
      await _userRef?.update({'name': userName, 'skinType': skinType});
    } catch (e) {
      debugPrint('AppState.addEntry RTDB error: $e');
    }

    await _persistLocal();
  }

  // ── Delete entry ───────────────────────────────────────────────────────────
  Future<void> deleteEntry(String id) async {
    _history.removeWhere((e) => e.id == id);
    notifyListeners();

    try {
      await _historyRef?.child(id).remove();
    } catch (e) {
      debugPrint('AppState.deleteEntry RTDB error: $e');
    }

    await _persistLocal();
  }

  // ── Clear all ──────────────────────────────────────────────────────────────
  Future<void> clearAll() async {
    _history.clear();
    notifyListeners();

    try {
      await _historyRef?.remove();
    } catch (e) {
      debugPrint('AppState.clearAll RTDB error: $e');
    }

    await _persistLocal();
  }

  // ── Reload (pull-to-refresh) ───────────────────────────────────────────────
  Future<void> reloadHistory() => _loadHistory();

  // ── Theme ──────────────────────────────────────────────────────────────────
  Future<void> setThemeMode(ThemeMode mode) async {
    themeMode = mode;
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(_kThemeMode, mode.index);
  }

  Future<void> setPaletteIndex(int index) async {
    paletteIndex = index;
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(_kPaletteIndex, index);
  }

  // ── Save profile (called from QuestionnaireScreen) ────────────────────────
  Future<void> saveProfile({
    required String name,
    required String type,
  }) async {
    // Always prefer the Firebase auth name over manually entered name
    final authName = _getAuthDisplayName();
    userName = (authName != null && authName.isNotEmpty) ? authName : name;
    skinType = type;
    _profileComplete = true; // ← Mark questionnaire as done — won't show again
    notifyListeners();

    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_kUserName, userName);
    await prefs.setString(_kSkinType, type);
    await prefs.setBool(_kProfileDone, true); // ← Persist the flag

    try {
      await _userRef?.update({'name': userName, 'skinType': skinType});
    } catch (e) {
      debugPrint('AppState.saveProfile RTDB error: $e');
    }
  }

  // ── Auth state changes ─────────────────────────────────────────────────────
  void setAuthenticated(bool value) {
    isAuthenticated = value;
    if (value) {
      final authName = _getAuthDisplayName();
      if (authName != null && authName.isNotEmpty) userName = authName;
      reloadHistory();
    } else {
      // Reset profile flag on logout so guest/new user starts fresh
      _profileComplete = false;
    }
    notifyListeners();
  }

  // ── Reset profile flag (call on sign-out) ─────────────────────────────────
  Future<void> resetProfileOnSignOut() async {
    _profileComplete = false;
    userName = '';
    skinType = '';
    _history.clear();
    notifyListeners();

    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_kProfileDone);
    await prefs.remove(_kUserName);
    await prefs.remove(_kSkinType);
  }

  // ── Legacy ─────────────────────────────────────────────────────────────────
  void addHistory(Map<String, dynamic> item) {
    addEntry(HistoryEntry(
      id: item['id']?.toString() ??
          DateTime.now().millisecondsSinceEpoch.toString(),
      date: item['date'] is DateTime
          ? item['date'] as DateTime
          : DateTime.now(),
      label: item['result']?.toString() ?? '',
      isMalignant: item['isMalignant'] as bool? ?? false,
      confidence: (item['confidence'] as num?)?.toDouble() ?? 0.0,
      probs: (item['probs'] as List?)
          ?.map((v) => (v as num).toDouble())
          .toList() ??
          [],
      imagePath: item['imagePath'] as String?,
    ));
  }

  // ── Local backup ───────────────────────────────────────────────────────────
  Future<void> _persistLocal() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(
        _kLocalHistory,
        jsonEncode(_history.map((e) => e.toJson()).toList()),
      );
    } catch (e) {
      debugPrint('AppState._persistLocal error: $e');
    }
  }
}