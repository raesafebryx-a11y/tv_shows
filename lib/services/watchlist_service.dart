import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/saved_series_model.dart';
import '../models/watch_list_model.dart';

class WatchlistService {
  static const _key = 'watchlist_data';

  // Kategori statis — tidak perlu database
  static final List<WatchListCategory> categories = [
    WatchListCategory(id: 1, name: 'Sedang Nonton'),
    WatchListCategory(id: 2, name: 'Rencana Nonton'),
    WatchListCategory(id: 3, name: 'Tamat'),
  ];

  static Future<List<SavedSeries>> getAll() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_key) ?? '[]';
    final list = jsonDecode(raw) as List;
    return list
        .map((e) => SavedSeries.fromMap(Map<String, dynamic>.from(e)))
        .toList();
  }

  static Future<List<SavedSeries>> getByListId(int listId) async {
    final all = await getAll();
    return all.where((s) => s.listId == listId).toList();
  }

  static Future<SavedSeries?> getByShowId(int showId) async {
    final all = await getAll();
    try {
      return all.firstWhere((s) => s.showId == showId);
    } catch (_) {
      return null;
    }
  }

  static Future<void> save(SavedSeries series) async {
    final all = await getAll();
    final idx = all.indexWhere((s) => s.showId == series.showId);
    if (idx >= 0) {
      all[idx] = series;
    } else {
      all.add(series);
    }
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_key, jsonEncode(all.map((e) => e.toMap()).toList()));
  }

  static Future<void> delete(int showId) async {
    final all = await getAll();
    all.removeWhere((s) => s.showId == showId);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_key, jsonEncode(all.map((e) => e.toMap()).toList()));
  }

  static Future<void> saveSeries(SavedSeries saved) async {}

  static Future<Object?> getSavedByShowId(int id) async {}
}
