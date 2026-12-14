import 'package:noteapps_ahmaddev02/data/services/firestore_note_service.dart';
import 'package:noteapps_ahmaddev02/domain/models/note_model.dart';

/// Single source of truth for reading, filtering, sorting, and mutating notes.
class NoteRepository {
  NoteRepository({required this._service});

  final NoteService _service;

  Stream<List<NoteModel>> watchNotes() => _service.watchNotes();

  Future<List<NoteModel>> fetchNotes() => _service.fetchNotes();

  Future<String> createNote(NoteModel note) => _service.createNote(note);

  Future<void> updateNote(NoteModel note) => _service.updateNote(note);

  Future<void> deleteNote(String id) => _service.deleteNote(id);

  Future<void> toggleFavorite(NoteModel note) {
    return _service.updateNote(
      note.copyWith(isFavorite: !note.isFavorite),
    );
  }

  Future<void> togglePin(NoteModel note) {
    return _service.updateNote(
      note.copyWith(isPinned: !note.isPinned),
    );
  }

  /// Applies search, filter tab, optional category filter, and sorting with pinned notes prioritized.
  List<NoteModel> queryNotes(
    List<NoteModel> source, {
    String searchQuery = '',
    NoteFilter filter = NoteFilter.all,
    String? category,
    NoteSortOrder sortOrder = NoteSortOrder.updatedDesc,
  }) {
    final query = searchQuery.trim().toLowerCase();
    final now = DateTime.now();

    Iterable<NoteModel> filtered = source.where((note) {
      if (query.isNotEmpty) {
        final inTitle = note.title.toLowerCase().contains(query);
        final inContent = note.content.toLowerCase().contains(query);
        final inCategory = note.category.toLowerCase().contains(query);
        if (!inTitle && !inContent && !inCategory) return false;
      }

      if (category != null &&
          category.isNotEmpty &&
          note.category.toLowerCase() != category.toLowerCase()) {
        return false;
      }

      switch (filter) {
        case NoteFilter.all:
          return true;
        case NoteFilter.favorites:
          return note.isFavorite;
        case NoteFilter.pinned:
          return note.isPinned;
        case NoteFilter.recent:
          final updated = note.updatedAt;
          if (updated == null) return true;
          return now.difference(updated).inDays <= 7;
      }
    });

    final result = filtered.toList();
    result.sort((a, b) {
      if (filter != NoteFilter.recent && a.isPinned != b.isPinned) {
        return a.isPinned ? -1 : 1;
      }
      switch (sortOrder) {
        case NoteSortOrder.updatedDesc:
          final aDate = a.updatedAt ?? DateTime.fromMillisecondsSinceEpoch(0);
          final bDate = b.updatedAt ?? DateTime.fromMillisecondsSinceEpoch(0);
          return bDate.compareTo(aDate);
        case NoteSortOrder.createdDesc:
          final aDate = a.createdAt ?? DateTime.fromMillisecondsSinceEpoch(0);
          final bDate = b.createdAt ?? DateTime.fromMillisecondsSinceEpoch(0);
          return bDate.compareTo(aDate);
        case NoteSortOrder.titleAsc:
          return a.title.toLowerCase().compareTo(b.title.toLowerCase());
      }
    });
    return result;
  }
}
