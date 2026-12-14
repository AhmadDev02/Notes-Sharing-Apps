import 'package:material_ui/material_ui.dart';
import 'package:noteapps_ahmaddev02/data/repositories/settings_repository.dart';
import 'package:noteapps_ahmaddev02/domain/models/note_model.dart';

/// ViewModel managing app appearance, editor preferences, and recent searches.
class SettingsViewModel extends ChangeNotifier {
  SettingsViewModel({required this._repository});

  final SettingsRepository _repository;

  AppSettingsState _state = const AppSettingsState();
  AppSettingsState get state => _state;

  bool _isLoaded = false;
  bool get isLoaded => _isLoaded;

  Future<void> load() async {
    _state = await _repository.loadSettings();
    _isLoaded = true;
    notifyListeners();
  }

  Future<void> setThemeMode(ThemeMode mode) async {
    if (_state.themeMode == mode) return;
    _state = _state.copyWith(themeMode: mode);
    notifyListeners();
    await _repository.setThemeMode(mode);
  }

  Future<void> setSortOrder(NoteSortOrder order) async {
    if (_state.sortOrder == order) return;
    _state = _state.copyWith(sortOrder: order);
    notifyListeners();
    await _repository.setSortOrder(order);
  }

  Future<void> setViewMode(NoteViewMode mode) async {
    if (_state.viewMode == mode) return;
    _state = _state.copyWith(viewMode: mode);
    notifyListeners();
    await _repository.setViewMode(mode);
  }

  Future<void> setAutosaveEnabled(bool enabled) async {
    if (_state.autosaveEnabled == enabled) return;
    _state = _state.copyWith(autosaveEnabled: enabled);
    notifyListeners();
    await _repository.setAutosaveEnabled(enabled);
  }

  Future<void> setRuledLinesEnabled(bool enabled) async {
    if (_state.ruledLinesEnabled == enabled) return;
    _state = _state.copyWith(ruledLinesEnabled: enabled);
    notifyListeners();
    await _repository.setRuledLinesEnabled(enabled);
  }

  Future<void> saveSearchQuery(String query) async {
    final updated =
        await _repository.saveSearchQuery(query, _state.recentSearches);
    _state = _state.copyWith(recentSearches: updated);
    notifyListeners();
  }

  Future<void> clearRecentSearches() async {
    final updated = await _repository.clearRecentSearches();
    _state = _state.copyWith(recentSearches: updated);
    notifyListeners();
  }
}
