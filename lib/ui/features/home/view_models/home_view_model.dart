import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:noteapps_ahmaddev02/data/repositories/note_repository.dart';
import 'package:noteapps_ahmaddev02/data/services/connectivity_service.dart';
import 'package:noteapps_ahmaddev02/domain/models/note_model.dart';
import 'package:noteapps_ahmaddev02/ui/features/settings/view_models/settings_view_model.dart';

/// ViewModel managing Home and Favorites note streams, filters, and CRUD actions.
class HomeViewModel extends ChangeNotifier {
  HomeViewModel({
    required this._noteRepository,
    required this._connectivityService,
    required this._settingsViewModel,
  }) {
    _settingsViewModel.addListener(_onSettingsChanged);
    _init();
  }

  final NoteRepository _noteRepository;
  final ConnectivityService _connectivityService;
  final SettingsViewModel _settingsViewModel;

  StreamSubscription<List<NoteModel>>? _notesSubscription;
  StreamSubscription<bool>? _connectivitySubscription;

  List<NoteModel> _allNotes = const <NoteModel>[];
  List<NoteModel> get allNotes => _allNotes;

  NoteFilter _selectedFilter = NoteFilter.all;
  NoteFilter get selectedFilter => _selectedFilter;

  String? _selectedCategory;
  String? get selectedCategory => _selectedCategory;

  String _searchQuery = '';
  String get searchQuery => _searchQuery;

  bool _isLoading = true;
  bool get isLoading => _isLoading;

  String? _errorMessage;
  String? get errorMessage => _errorMessage;

  bool _isOnline = true;
  bool get isOnline => _isOnline;

  NoteSortOrder get sortOrder => _settingsViewModel.state.sortOrder;
  NoteViewMode get viewMode => _settingsViewModel.state.viewMode;

  int get totalCount => _allNotes.length;
  int get pinnedCount => _allNotes.where((n) => n.isPinned).length;
  int get favoriteCount => _allNotes.where((n) => n.isFavorite).length;

  List<NoteModel> get filteredNotes => _noteRepository.queryNotes(
        _allNotes,
        searchQuery: _searchQuery,
        filter: _selectedFilter,
        category: _selectedCategory,
        sortOrder: sortOrder,
      );

  List<NoteModel> get favoriteNotes => _noteRepository.queryNotes(
        _allNotes,
        filter: NoteFilter.favorites,
        sortOrder: sortOrder,
      );

  void _init() {
    _subscribeNotes();
    _checkConnectivity();
  }

  void _onSettingsChanged() {
    notifyListeners();
  }

  void _subscribeNotes() {
    _notesSubscription?.cancel();
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    _notesSubscription = _noteRepository.watchNotes().listen(
      (notes) {
        _allNotes = notes;
        _isLoading = false;
        _errorMessage = null;
        notifyListeners();
      },
      onError: (Object error) {
        _isLoading = false;
        _errorMessage = 'Could not load your notes. Check your connection and try again.';
        notifyListeners();
      },
    );
  }

  Future<void> _checkConnectivity() async {
    try {
      _isOnline = await _connectivityService.isOnline();
      notifyListeners();
      _connectivitySubscription =
          _connectivityService.watchIsOnline().listen((online) {
        if (_isOnline != online) {
          _isOnline = online;
          notifyListeners();
        }
      });
    } catch (_) {
      // If connectivity plugin is unavailable in tests or unsupported desktop targets,
      // assume online so Firestore remains usable.
    }
  }

  Future<void> refresh() async {
    try {
      final fetched = await _noteRepository.fetchNotes();
      _allNotes = fetched;
      _errorMessage = null;
      _isLoading = false;
      notifyListeners();
    } catch (_) {
      _errorMessage = 'Unable to refresh notes right now.';
      _isLoading = false;
      notifyListeners();
    }
  }

  void retry() {
    _subscribeNotes();
  }

  void setFilter(NoteFilter filter) {
    if (_selectedFilter == filter) return;
    _selectedFilter = filter;
    notifyListeners();
  }

  void setCategory(String? category) {
    final normalized = category == _selectedCategory ? null : category;
    _selectedCategory = normalized;
    notifyListeners();
  }

  void setSearchQuery(String query) {
    if (_searchQuery == query) return;
    _searchQuery = query;
    notifyListeners();
  }

  Future<void> toggleFavorite(NoteModel note) async {
    await _noteRepository.toggleFavorite(note);
  }

  Future<void> togglePin(NoteModel note) async {
    await _noteRepository.togglePin(note);
  }

  Future<void> deleteNote(NoteModel note) async {
    await _noteRepository.deleteNote(note.id);
  }

  @override
  void dispose() {
    _settingsViewModel.removeListener(_onSettingsChanged);
    _notesSubscription?.cancel();
    _connectivitySubscription?.cancel();
    super.dispose();
  }
}
