import 'package:material_ui/material_ui.dart';
import 'package:noteapps_ahmaddev02/data/services/preferences_service.dart';
import 'package:noteapps_ahmaddev02/domain/models/note_model.dart';

/// Immutable snapshot of persistent app settings.
class AppSettingsState {
  const AppSettingsState({
    this.themeMode = ThemeMode.system,
    this.sortOrder = NoteSortOrder.updatedDesc,
    this.viewMode = NoteViewMode.grid,
    this.autosaveEnabled = true,
    this.ruledLinesEnabled = true,
    this.recentSearches = const <String>[],
  });

  final ThemeMode themeMode;
  final NoteSortOrder sortOrder;
  final NoteViewMode viewMode;
  final bool autosaveEnabled;
  final bool ruledLinesEnabled;
  final List<String> recentSearches;

  AppSettingsState copyWith({
    ThemeMode? themeMode,
    NoteSortOrder? sortOrder,
    NoteViewMode? viewMode,
    bool? autosaveEnabled,
    bool? ruledLinesEnabled,
    List<String>? recentSearches,
  }) {
    return AppSettingsState(
      themeMode: themeMode ?? this.themeMode,
      sortOrder: sortOrder ?? this.sortOrder,
      viewMode: viewMode ?? this.viewMode,
      autosaveEnabled: autosaveEnabled ?? this.autosaveEnabled,
      ruledLinesEnabled: ruledLinesEnabled ?? this.ruledLinesEnabled,
      recentSearches: recentSearches ?? this.recentSearches,
    );
  }
}

/// Repository managing persistent app settings and recent searches.
class SettingsRepository {
  SettingsRepository({required PreferencesService preferencesService})
      : _prefs = preferencesService;

  final PreferencesService _prefs;

  Future<AppSettingsState> loadSettings() async {
    final results = await Future.wait<dynamic>(<Future<dynamic>>[
      _prefs.getThemeMode(),
      _prefs.getSortOrder(),
      _prefs.getViewMode(),
      _prefs.getAutosaveEnabled(),
      _prefs.getRuledLinesEnabled(),
      _prefs.getRecentSearches(),
    ]);
    return AppSettingsState(
      themeMode: results[0] as ThemeMode,
      sortOrder: results[1] as NoteSortOrder,
      viewMode: results[2] as NoteViewMode,
      autosaveEnabled: results[3] as bool,
      ruledLinesEnabled: results[4] as bool,
      recentSearches: List<String>.unmodifiable(results[5] as List<String>),
    );
  }

  Future<void> setThemeMode(ThemeMode mode) => _prefs.setThemeMode(mode);
  Future<void> setSortOrder(NoteSortOrder order) => _prefs.setSortOrder(order);
  Future<void> setViewMode(NoteViewMode mode) => _prefs.setViewMode(mode);
  Future<void> setAutosaveEnabled(bool enabled) =>
      _prefs.setAutosaveEnabled(enabled);
  Future<void> setRuledLinesEnabled(bool enabled) =>
      _prefs.setRuledLinesEnabled(enabled);

  Future<List<String>> saveSearchQuery(
    String query,
    List<String> current,
  ) async {
    final trimmed = query.trim();
    if (trimmed.isEmpty) return current;
    final updated = <String>[
      trimmed,
      ...current.where((item) => item.toLowerCase() != trimmed.toLowerCase()),
    ].take(6).toList();
    await _prefs.setRecentSearches(updated);
    return List<String>.unmodifiable(updated);
  }

  Future<List<String>> clearRecentSearches() async {
    await _prefs.setRecentSearches(const <String>[]);
    return const <String>[];
  }
}
