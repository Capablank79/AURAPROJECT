import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../core/providers/app_providers.dart';
import '../data/catalog_repository.dart';
import '../models/scan_history_entry.dart';

const String _scanHistoryPrefsKey = 'auradeck_scan_history_v2';
const int maxScanHistoryEntries = 50;

class ScanHistoryNotifier extends Notifier<List<ScanHistoryEntry>> {
  SharedPreferences? _prefs;

  @override
  List<ScanHistoryEntry> build() {
    try {
      _prefs = ref.read(sharedPreferencesProvider);
    } catch (_) {
      _prefs = null;
    }
    return _load();
  }

  List<ScanHistoryEntry> _load() {
    final raw = _prefs?.getString(_scanHistoryPrefsKey);
    if (raw == null || raw.isEmpty) {
      return const [];
    }
    try {
      final decoded = jsonDecode(raw);
      if (decoded is! List) return const [];
      return decoded
          .whereType<Map>()
          .map((e) => ScanHistoryEntry.fromJson(Map<String, dynamic>.from(e)))
          .take(maxScanHistoryEntries)
          .toList(growable: false);
    } catch (_) {
      return const [];
    }
  }

  Future<void> _persist(List<ScanHistoryEntry> items) async {
    await _prefs?.setString(
      _scanHistoryPrefsKey,
      jsonEncode(items.map((e) => e.toJson()).toList(growable: false)),
    );
  }

  void recordScan(CatalogResult result) {
    final entry = ScanHistoryEntry.fromCatalogResult(result);
    final next = [entry, ...state];
    final trimmed = next.length > maxScanHistoryEntries
        ? next.sublist(0, maxScanHistoryEntries)
        : next;
    state = trimmed;
    _persist(trimmed);
  }

  void saveTranslation(int index, String translated) {
    if (index < 0 || index >= state.length) return;
    final next = List<ScanHistoryEntry>.from(state);
    next[index] = next[index].copyWith(translatedText: translated);
    state = next;
    _persist(next);
  }

  void clear() {
    state = const [];
    _prefs?.remove(_scanHistoryPrefsKey);
  }
}

final scanHistoryProvider =
    NotifierProvider<ScanHistoryNotifier, List<ScanHistoryEntry>>(
      ScanHistoryNotifier.new,
    );
