import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:noteapps_ahmaddev02/data/repositories/note_repository.dart';
import 'package:noteapps_ahmaddev02/domain/models/note_model.dart';

/// ViewModel keeping [NoteDetailScreen] synchronized with live repository updates.
class NoteDetailViewModel extends ChangeNotifier {
  NoteDetailViewModel({
    required this._noteRepository,
    required NoteModel initialNote,
  })  : _note = initialNote {
    _subscription = _noteRepository.watchNotes().listen((notes) {
      for (final item in notes) {
        if (item.id == _note.id) {
          if (item != _note) {
            _note = item;
            notifyListeners();
          }
          return;
        }
      }
    });
  }

  final NoteRepository _noteRepository;
  StreamSubscription<List<NoteModel>>? _subscription;

  NoteModel _note;
  NoteModel get note => _note;

  bool _isBusy = false;
  bool get isBusy => _isBusy;

  Future<void> toggleFavorite() async {
    final updated = _note.copyWith(isFavorite: !_note.isFavorite);
    _note = updated;
    notifyListeners();
    await _noteRepository.updateNote(updated);
  }

  Future<void> togglePin() async {
    final updated = _note.copyWith(isPinned: !_note.isPinned);
    _note = updated;
    notifyListeners();
    await _noteRepository.updateNote(updated);
  }

  Future<bool> deleteNote() async {
    _isBusy = true;
    notifyListeners();
    try {
      await _noteRepository.deleteNote(_note.id);
      return true;
    } catch (_) {
      _isBusy = false;
      notifyListeners();
      return false;
    }
  }

  void applyUpdatedNote(NoteModel updated) {
    _note = updated;
    notifyListeners();
  }

  @override
  void dispose() {
    _subscription?.cancel();
    super.dispose();
  }
}
