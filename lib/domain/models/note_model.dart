/// Core domain model representing a single paper note sheet.
class NoteModel {
  const NoteModel({
    required this.id,
    required this.title,
    required this.content,
    required this.creationDate,
    required this.updatedDate,
    required this.colorId,
    this.category = defaultCategory,
    this.isFavorite = false,
    this.isPinned = false,
  });

  static const String defaultCategory = 'Personal';
  static const List<String> presetCategories = <String>[
    'Personal',
    'Work',
    'Ideas',
    'Study',
    'Journal',
  ];

  final String id;
  final String title;
  final String content;
  final String creationDate;
  final String updatedDate;
  final int colorId;
  final String category;
  final bool isFavorite;
  final bool isPinned;

  DateTime? get createdAt => tryParseTimestamp(creationDate);
  DateTime? get updatedAt => tryParseTimestamp(updatedDate) ?? createdAt;

  /// Formats a [DateTime] into the Firestore timestamp format used by the app.
  static String formatTimestamp(DateTime dt) {
    final y = dt.year.toString().padLeft(4, '0');
    final m = dt.month.toString().padLeft(2, '0');
    final d = dt.day.toString().padLeft(2, '0');
    final h = dt.hour.toString().padLeft(2, '0');
    final min = dt.minute.toString().padLeft(2, '0');
    final sec = dt.second.toString().padLeft(2, '0');
    return '$y-$m-$d $h:$min:$sec';
  }

  /// Parses timestamps formatted as `yyyy-MM-dd HH:mm:ss` or ISO-8601.
  static DateTime? tryParseTimestamp(String raw) {
    final trimmed = raw.trim();
    if (trimmed.isEmpty) return null;
    final isoCandidate = trimmed.contains('T')
        ? trimmed
        : trimmed.replaceFirst(' ', 'T');
    return DateTime.tryParse(isoCandidate);
  }

  /// Formats a human-readable relative or short date label without em dashes.
  static String formatDisplayDate(String raw) {
    final dt = tryParseTimestamp(raw);
    if (dt == null) return raw;
    const months = <String>[
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec',
    ];
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final dateOnly = DateTime(dt.year, dt.month, dt.day);
    final diffDays = today.difference(dateOnly).inDays;
    final timeStr =
        '${dt.hour.toString().padLeft(2, '0')}:${dt.minute.toString().padLeft(2, '0')}';

    if (diffDays == 0) return 'Today, $timeStr';
    if (diffDays == 1) return 'Yesterday, $timeStr';
    if (dt.year == now.year) {
      return '${dt.day} ${months[dt.month - 1]}, $timeStr';
    }
    return '${dt.day} ${months[dt.month - 1]} ${dt.year}';
  }

  factory NoteModel.fromMap(String id, Map<String, dynamic> map) {
    final creation = (map['creation_date'] as String?) ?? '';
    final updated = (map['updated_date'] as String?) ?? creation;
    final rawColorId = map['color_id'];
    final parsedColorId = rawColorId is int
        ? rawColorId
        : int.tryParse(rawColorId?.toString() ?? '') ?? 0;
    final rawCategory = (map['category'] as String?)?.trim() ?? '';

    return NoteModel(
      id: id,
      title: (map['note_title'] as String?) ?? '',
      content: (map['note_content'] as String?) ?? '',
      creationDate: creation,
      updatedDate: updated.isEmpty ? creation : updated,
      colorId: parsedColorId < 0 ? 0 : parsedColorId,
      category: rawCategory.isEmpty ? defaultCategory : rawCategory,
      isFavorite: map['is_favorite'] == true,
      isPinned: map['is_pinned'] == true,
    );
  }

  Map<String, dynamic> toMap() {
    return <String, dynamic>{
      'note_title': title,
      'note_content': content,
      'creation_date': creationDate,
      'updated_date': updatedDate,
      'color_id': colorId,
      'category': category,
      'is_favorite': isFavorite,
      'is_pinned': isPinned,
    };
  }

  NoteModel copyWith({
    String? id,
    String? title,
    String? content,
    String? creationDate,
    String? updatedDate,
    int? colorId,
    String? category,
    bool? isFavorite,
    bool? isPinned,
  }) {
    return NoteModel(
      id: id ?? this.id,
      title: title ?? this.title,
      content: content ?? this.content,
      creationDate: creationDate ?? this.creationDate,
      updatedDate: updatedDate ?? this.updatedDate,
      colorId: colorId ?? this.colorId,
      category: category ?? this.category,
      isFavorite: isFavorite ?? this.isFavorite,
      isPinned: isPinned ?? this.isPinned,
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is NoteModel &&
        other.id == id &&
        other.title == title &&
        other.content == content &&
        other.creationDate == creationDate &&
        other.updatedDate == updatedDate &&
        other.colorId == colorId &&
        other.category == category &&
        other.isFavorite == isFavorite &&
        other.isPinned == isPinned;
  }

  @override
  int get hashCode => Object.hash(
        id,
        title,
        content,
        creationDate,
        updatedDate,
        colorId,
        category,
        isFavorite,
        isPinned,
      );
}

/// Filter tabs available on the Home screen.
enum NoteFilter {
  all('All'),
  favorites('Favorites'),
  pinned('Pinned'),
  recent('Recent');

  const NoteFilter(this.label);
  final String label;
}

/// Sorting preference for notes collection.
enum NoteSortOrder {
  updatedDesc('Last updated'),
  createdDesc('Newest created'),
  titleAsc('Title A to Z');

  const NoteSortOrder(this.label);
  final String label;
}

/// Layout preference for the Home notes collection.
enum NoteViewMode {
  grid('Grid'),
  list('List');

  const NoteViewMode(this.label);
  final String label;
}
