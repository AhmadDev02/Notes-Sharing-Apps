import 'package:material_ui/material_ui.dart';
import 'package:noteapps_ahmaddev02/data/repositories/note_repository.dart';
import 'package:noteapps_ahmaddev02/domain/models/note_model.dart';
import 'package:noteapps_ahmaddev02/ui/features/home/view_models/home_view_model.dart';
import 'package:noteapps_ahmaddev02/ui/features/settings/view_models/settings_view_model.dart';

/// ViewModel managing full-screen note search and recent query history.
class SearchViewModel extends ChangeNotifier {
  SearchViewModel({
    required this._noteRepository,
    required this._homeViewModel,
    required this._settingsViewModel,
  }) {
    _homeViewModel.addListener(_onDependenciesChanged);
    _settingsViewModel.addListener(_onDependenciesChanged);
  }

  final NoteRepository _noteRepository;
  final HomeViewModel _homeViewModel;
  final SettingsViewModel _settingsViewModel;

  String _query = '';
  String get query => _query;

  String? _selectedCategory;
  String? get selectedCategory => _selectedCategory;

  List<String> get recentSearches => _settingsViewModel.state.recentSearches;

  List<NoteModel> get results {
    if (_query.trim().isEmpty && _selectedCategory == null) {
      return const <NoteModel>[];
    }
    return _noteRepository.queryNotes(
      _homeViewModel.allNotes,
      searchQuery: _query,
      category: _selectedCategory,
      sortOrder: _settingsViewModel.state.sortOrder,
    );
  }

  void _onDependenciesChanged() {
    notifyListeners();
  }

  void setQuery(String value) {
    if (_query == value) return;
    _query = value;
    notifyListeners();
  }

  void setCategory(String? category) {
    _selectedCategory = category == _selectedCategory ? null : category;
    notifyListeners();
  }

  Future<void> commitSearch(String query) async {
    _query = query;
    notifyListeners();
    await _settingsViewModel.saveSearchQuery(query);
  }

  Future<void> clearRecentSearches() async {
    await _settingsViewModel.clearRecentSearches();
  }

  @override
  void dispose() {
    _homeViewModel.removeListener(_onDependenciesChanged);
    _settingsViewModel.removeListener(_onDependenciesChanged);
    super.dispose();
  }
}
