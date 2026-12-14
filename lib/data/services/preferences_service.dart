import 'package:material_ui/material_ui.dart';
import 'package:noteapps_ahmaddev02/domain/models/note_model.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Persistent local preferences service backed by `SharedPreferences`.
class PreferencesService {
  static const String _themeModeKey = 'paper_notes_theme_mode';
  static const String _sortOrderKey = 'paper_notes_sort_order';
  static const String _viewModeKey = 'paper_notes_view_mode';
  static const String _autosaveKey = 'paper_notes_autosave';
  static const String _ruledLinesKey = 'paper_notes_ruled_lines';
  static const String _recentSearchesKey = 'paper_notes_recent_searches';

  Future<SharedPreferences> get _prefs => SharedPreferences.getInstance();

  Future<ThemeMode> getThemeMode() async {
    final prefs = await _prefs;
    final raw = prefs.getString(_themeModeKey);
    return ThemeMode.values.firstWhere(
      (m) => m.name == raw,
      orElse: () => ThemeMode.system,
    );
  }

  Future<void> setThemeMode(ThemeMode mode) async {
    final prefs = await _prefs;
    await prefs.setString(_themeModeKey, mode.name);
  }

  Future<NoteSortOrder> getSortOrder() async {
    final prefs = await _prefs;
    final raw = prefs.getString(_sortOrderKey);
    return NoteSortOrder.values.firstWhere(
      (s) => s.name == raw,
      orElse: () => NoteSortOrder.updatedDesc,
    );
  }

  Future<void> setSortOrder(NoteSortOrder order) async {
    final prefs = await _prefs;
    await prefs.setString(_sortOrderKey, order.name);
  }

  Future<NoteViewMode> getViewMode() async {
    final prefs = await _prefs;
    final raw = prefs.getString(_viewModeKey);
    return NoteViewMode.values.firstWhere(
      (v) => v.name == raw,
      orElse: () => NoteViewMode.grid,
    );
  }

  Future<void> setViewMode(NoteViewMode mode) async {
    final prefs = await _prefs;
    await prefs.setString(_viewModeKey, mode.name);
  }

  Future<bool> getAutosaveEnabled() async {
    final prefs = await _prefs;
    return prefs.getBool(_autosaveKey) ?? true;
  }

  Future<void> setAutosaveEnabled(bool enabled) async {
    final prefs = await _prefs;
    await prefs.setBool(_autosaveKey, enabled);
  }

  Future<bool> getRuledLinesEnabled() async {
    final prefs = await _prefs;
    return prefs.getBool(_ruledLinesKey) ?? true;
  }

  Future<void> setRuledLinesEnabled(bool enabled) async {
    final prefs = await _prefs;
    await prefs.setBool(_ruledLinesKey, enabled);
  }

  Future<List<String>> getRecentSearches() async {
    final prefs = await _prefs;
    return prefs.getStringList(_recentSearchesKey) ?? const <String>[];
  }

  Future<void> setRecentSearches(List<String> queries) async {
    final prefs = await _prefs;
    await prefs.setStringList(_recentSearchesKey, queries);
  }
}
