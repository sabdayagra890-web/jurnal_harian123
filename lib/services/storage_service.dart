import 'package:shared_preferences/shared_preferences.dart';

import '../models/journal_model.dart';

class StorageService {
  static const String _storageKey = 'jurnal_harian123_data';

  Future<void> saveJournals(List<JournalEntry> journals) async {
    final prefs = await SharedPreferences.getInstance();
    final List<String> jsonList = journals
        .map((entry) => entry.toJson())
        .toList();
    await prefs.setStringList(_storageKey, jsonList);
  }

  Future<List<JournalEntry>> loadJournals() async {
    final prefs = await SharedPreferences.getInstance();
    final List<String>? jsonList = prefs.getStringList(_storageKey);

    if (jsonList == null) {
      return [];
    }

    return jsonList.map((jsonStr) => JournalEntry.fromJson(jsonStr)).toList();
  }
}
