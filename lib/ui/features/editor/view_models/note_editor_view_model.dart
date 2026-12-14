import 'dart:async';
import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';
import 'package:noteapps_ahmaddev02/data/repositories/note_repository.dart';
import 'package:noteapps_ahmaddev02/domain/models/note_model.dart';

/// Persistence status shown in the Note Editor header.
enum EditorSaveStatus {
  idle,
  unsaved,
  saving,
  saved,
  error,
}

/// ViewModel handling note creation, editing, validation, and optional autosave.
class NoteEditorViewModel extends ChangeNotifier {
  NoteEditorViewModel({
    required this._noteRepository,
    NoteModel? initialNote,
    required this.autosaveEnabled,
    int paletteLength = 6,
  })  : _existingId = initialNote?.id,
        _creationDate = initialNote?.creationDate ??
            NoteModel.formatTimestamp(DateTime.now()),
        _updatedDate = initialNote?.updatedDate ??
            NoteModel.formatTimestamp(DateTime.now()),
        _colorId = initialNote?.colorId ?? math.Random().nextInt(paletteLength),
        _category = initialNote?.category ?? NoteModel.defaultCategory,
        _isFavorite = initialNote?.isFavorite ?? false,
        _isPinned = initialNote?.isPinned ?? false,
        _lastSavedTitle = initialNote?.title ?? '',
        _lastSavedContent = initialNote?.content ?? '',
        _lastSavedCategory = initialNote?.category ?? NoteModel.defaultCategory,
        _lastSavedColorId = initialNote?.colorId ?? 0,
        _lastSavedFavorite = initialNote?.isFavorite ?? false,
        _lastSavedPinned = initialNote?.isPinned ?? false {
    if (initialNote == null) {
      _lastSavedColorId = _colorId;
    }
    titleController = TextEditingController(text: _lastSavedTitle);
    contentController = TextEditingController(text: _lastSavedContent);
    titleController.addListener(_onFieldChanged);
    contentController.addListener(_onFieldChanged);
  }

  final NoteRepository _noteRepository;
  final bool autosaveEnabled;

  late final TextEditingController titleController;
  late final TextEditingController contentController;

  String? _existingId;
  final String _creationDate;
  String _updatedDate;
  int _colorId;
  String _category;
  bool _isFavorite;
  bool _isPinned;

  String _lastSavedTitle;
  String _lastSavedContent;
  String _lastSavedCategory;
  int _lastSavedColorId;
  bool _lastSavedFavorite;
  bool _lastSavedPinned;

  Timer? _autosaveTimer;
  EditorSaveStatus _saveStatus = EditorSaveStatus.idle;
  String? _errorMessage;

  bool get isEditing => _existingId != null;
  String? get existingId => _existingId;
  String get creationDate => _creationDate;
  String get updatedDate => _updatedDate;
  int get colorId => _colorId;
  String get category => _category;
  bool get isFavorite => _isFavorite;
  bool get isPinned => _isPinned;
  EditorSaveStatus get saveStatus => _saveStatus;
  String? get errorMessage => _errorMessage;

  bool get hasUnsavedChanges {
    return titleController.text != _lastSavedTitle ||
        contentController.text != _lastSavedContent ||
        _category != _lastSavedCategory ||
        _colorId != _lastSavedColorId ||
        _isFavorite != _lastSavedFavorite ||
        _isPinned != _lastSavedPinned;
  }

  NoteModel get currentNote => NoteModel(
        id: _existingId ?? '',
        title: titleController.text.trim(),
        content: contentController.text.trimRight(),
        creationDate: _creationDate,
        updatedDate: _updatedDate,
        colorId: _colorId,
        category: _category,
        isFavorite: _isFavorite,
        isPinned: _isPinned,
      );

  void _onFieldChanged() {
    _errorMessage = null;
    if (hasUnsavedChanges) {
      _saveStatus = EditorSaveStatus.unsaved;
      notifyListeners();
      _scheduleAutosave();
    } else if (_saveStatus == EditorSaveStatus.unsaved) {
      _saveStatus =
          _existingId != null ? EditorSaveStatus.saved : EditorSaveStatus.idle;
      notifyListeners();
    }
  }

  void _scheduleAutosave() {
    if (!autosaveEnabled) return;
    if (titleController.text.trim().isEmpty &&
        contentController.text.trim().isEmpty) {
      return;
    }
    _autosaveTimer?.cancel();
    _autosaveTimer = Timer(const Duration(milliseconds: 1200), () {
      save(isAutosave: true);
    });
  }

  void setCategory(String category) {
    if (_category == category) return;
    _category = category;
    _onFieldChanged();
  }

  void setColorId(int colorId) {
    if (_colorId == colorId) return;
    _colorId = colorId;
    _onFieldChanged();
  }

  void toggleFavorite() {
    _isFavorite = !_isFavorite;
    _onFieldChanged();
  }

  void togglePin() {
    _isPinned = !_isPinned;
    _onFieldChanged();
  }

  /// Validates and persists the note to Firestore.
  Future<bool> save({bool isAutosave = false}) async {
    _autosaveTimer?.cancel();
    final trimmedTitle = titleController.text.trim();
    final trimmedContent = contentController.text.trim();

    if (trimmedTitle.isEmpty && trimmedContent.isEmpty) {
      if (!isAutosave) {
        _errorMessage = 'Please add a title or write something before saving.';
        _saveStatus = EditorSaveStatus.error;
        notifyListeners();
      }
      return false;
    }

    _saveStatus = EditorSaveStatus.saving;
    _errorMessage = null;
    notifyListeners();

    final nowStr = NoteModel.formatTimestamp(DateTime.now());
    final noteToSave = NoteModel(
      id: _existingId ?? '',
      title: trimmedTitle.isEmpty ? 'Untitled note' : trimmedTitle,
      content: contentController.text.trimRight(),
      creationDate: _creationDate,
      updatedDate: nowStr,
      colorId: _colorId,
      category: _category,
      isFavorite: _isFavorite,
      isPinned: _isPinned,
    );

    try {
      if (_existingId == null) {
        final newId = await _noteRepository.createNote(noteToSave);
        _existingId = newId;
      } else {
        await _noteRepository.updateNote(noteToSave);
      }
      _updatedDate = nowStr;
      _lastSavedTitle = titleController.text;
      _lastSavedContent = contentController.text;
      _lastSavedCategory = _category;
      _lastSavedColorId = _colorId;
      _lastSavedFavorite = _isFavorite;
      _lastSavedPinned = _isPinned;
      _saveStatus = EditorSaveStatus.saved;
      notifyListeners();
      return true;
    } catch (_) {
      _saveStatus = EditorSaveStatus.error;
      _errorMessage = 'Failed to save changes. Please try again.';
      notifyListeners();
      return false;
    }
  }

  Future<bool> deleteNote() async {
    _autosaveTimer?.cancel();
    if (_existingId == null) return true;
    try {
      await _noteRepository.deleteNote(_existingId!);
      return true;
    } catch (_) {
      _saveStatus = EditorSaveStatus.error;
      _errorMessage = 'Failed to delete this note. Please try again.';
      notifyListeners();
      return false;
    }
  }

  @override
  void dispose() {
    _autosaveTimer?.cancel();
    titleController.removeListener(_onFieldChanged);
    contentController.removeListener(_onFieldChanged);
    titleController.dispose();
    contentController.dispose();
    super.dispose();
  }
}
