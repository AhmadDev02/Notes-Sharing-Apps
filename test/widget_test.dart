import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:material_ui/material_ui.dart';
import 'package:noteapps_ahmaddev02/data/repositories/note_repository.dart';
import 'package:noteapps_ahmaddev02/data/repositories/settings_repository.dart';
import 'package:noteapps_ahmaddev02/data/services/connectivity_service.dart';
import 'package:noteapps_ahmaddev02/data/services/firestore_note_service.dart';
import 'package:noteapps_ahmaddev02/data/services/preferences_service.dart';
import 'package:noteapps_ahmaddev02/domain/models/note_model.dart';
import 'package:noteapps_ahmaddev02/main.dart';
import 'package:noteapps_ahmaddev02/ui/core/theme/paper_colors.dart';
import 'package:noteapps_ahmaddev02/ui/core/widgets/custom_bottom_navigation.dart';
import 'package:noteapps_ahmaddev02/ui/core/widgets/paper_fold/folded_paper_card.dart';
import 'package:noteapps_ahmaddev02/ui/features/home/view_models/home_view_model.dart';
import 'package:noteapps_ahmaddev02/ui/features/settings/view_models/settings_view_model.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _InMemoryNoteService implements NoteService {
  _InMemoryNoteService([List<NoteModel> initial = const <NoteModel>[]])
      : _notes = List<NoteModel>.from(initial);

  final List<NoteModel> _notes;
  final StreamController<List<NoteModel>> _controller =
      StreamController<List<NoteModel>>.broadcast();
  int _counter = 100;

  void _emit() {
    _controller.add(List<NoteModel>.unmodifiable(_notes));
  }

  @override
  Stream<List<NoteModel>> watchNotes() async* {
    yield List<NoteModel>.unmodifiable(_notes);
    yield* _controller.stream;
  }

  @override
  Future<List<NoteModel>> fetchNotes() async =>
      List<NoteModel>.unmodifiable(_notes);

  @override
  Future<String> createNote(NoteModel note) async {
    final id = 'note_${++_counter}';
    _notes.add(note.copyWith(id: id));
    _emit();
    return id;
  }

  @override
  Future<void> updateNote(NoteModel note) async {
    final idx = _notes.indexWhere((n) => n.id == note.id);
    if (idx != -1) {
      _notes[idx] = note;
      _emit();
    }
  }

  @override
  Future<void> deleteNote(String id) async {
    _notes.removeWhere((n) => n.id == id);
    _emit();
  }

  void dispose() {
    _controller.close();
  }
}

class _FakeConnectivityService extends ConnectivityService {
  @override
  Future<bool> isOnline() async => true;

  @override
  Stream<bool> watchIsOnline() => Stream<bool>.value(true);
}

Future<({
  PaperNotesApp app,
  _InMemoryNoteService service,
  HomeViewModel homeViewModel,
  SettingsViewModel settingsViewModel,
})> _buildTestHarness([List<NoteModel>? initialNotes]) async {
  SharedPreferences.setMockInitialValues(<String, Object>{});
  final prefs = PreferencesService();
  final settingsRepo = SettingsRepository(preferencesService: prefs);
  final settingsVm = SettingsViewModel(repository: settingsRepo);
  await settingsVm.load();

  final service = _InMemoryNoteService(
    initialNotes ??
        <NoteModel>[
          const NoteModel(
            id: '1',
            title: 'Notebook Architecture',
            content: 'Keep paper folding responsive and crisp across devices.',
            creationDate: '2026-12-13 09:00:00',
            updatedDate: '2026-12-14 08:30:00',
            colorId: 0,
            category: 'Work',
            isFavorite: true,
            isPinned: true,
          ),
          const NoteModel(
            id: '2',
            title: 'Weekend Reading List',
            content: 'Typography essays and editorial layout studies.',
            creationDate: '2026-12-10 14:15:00',
            updatedDate: '2026-12-11 10:00:00',
            colorId: 2,
            category: 'Personal',
            isFavorite: false,
            isPinned: false,
          ),
        ],
  );
  final noteRepo = NoteRepository(service: service);
  final homeVm = HomeViewModel(
    noteRepository: noteRepo,
    connectivityService: _FakeConnectivityService(),
    settingsViewModel: settingsVm,
  );

  return (
    app: PaperNotesApp(
      noteRepository: noteRepo,
      settingsViewModel: settingsVm,
      homeViewModel: homeVm,
    ),
    service: service,
    homeViewModel: homeVm,
    settingsViewModel: settingsVm,
  );
}

void main() {
  setUpAll(() {
    GoogleFonts.config.allowRuntimeFetching = false;
  });

  testWidgets('Home screen renders digital paper notebook UI and filter chips',
      (WidgetTester tester) async {
    final harness = await _buildTestHarness();
    addTearDown(() {
      harness.homeViewModel.dispose();
      harness.settingsViewModel.dispose();
      harness.service.dispose();
    });

    await tester.pumpWidget(harness.app);
    await tester.pumpAndSettle();

    expect(find.text('My Notes'), findsOneWidget);
    expect(find.text('Capture your thoughts'), findsOneWidget);
    expect(find.text('Create New Note'), findsOneWidget);
    expect(find.text('Notebook Architecture'), findsOneWidget);
    expect(find.text('Weekend Reading List'), findsOneWidget);
    expect(find.byType(FoldedPaperCard), findsNWidgets(2));

    // Filter to Favorites only
    await tester.tap(find.text('Favorites').first);
    await tester.pumpAndSettle();
    expect(find.text('Notebook Architecture'), findsOneWidget);
    expect(find.text('Weekend Reading List'), findsNothing);

    // Back to All and search
    await tester.tap(find.text('All').first);
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).first, 'Reading');
    await tester.pumpAndSettle();
    expect(find.text('Weekend Reading List'), findsOneWidget);
    expect(find.text('Notebook Architecture'), findsNothing);
  });

  testWidgets('Create, view detail, edit, and delete note end-to-end',
      (WidgetTester tester) async {
    final harness = await _buildTestHarness(const <NoteModel>[]);
    addTearDown(() {
      harness.homeViewModel.dispose();
      harness.settingsViewModel.dispose();
      harness.service.dispose();
    });

    await tester.pumpWidget(harness.app);
    await tester.pumpAndSettle();

    expect(find.text('Your notebook is empty'), findsOneWidget);

    // Open Note Editor via Create New Note card
    await tester.tap(find.text('Create New Note'));
    await tester.pumpAndSettle();

    await tester.enterText(
      find.widgetWithText(TextField, 'Note title...'),
      'Paper Fold Idea',
    );
    await tester.enterText(
      find.widgetWithText(TextField, 'Start writing on this paper sheet...'),
      'Dynamic shadow follows the folded corner lift.',
    );
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();

    // Navigate back to Home
    await tester.tap(find.byTooltip('Back'));
    await tester.pumpAndSettle();

    expect(find.text('Paper Fold Idea'), findsOneWidget);

    // Scroll card clearly above the bottom navigation bar before tapping.
    await tester.drag(find.byType(CustomScrollView).first, const Offset(0, -240));
    await tester.pumpAndSettle();

    // Open Detail screen
    await tester.tap(find.text('Paper Fold Idea'));
    await tester.pumpAndSettle();
    expect(
      find.text('Dynamic shadow follows the folded corner lift.'),
      findsOneWidget,
    );

    // Delete with confirmation dialog
    await tester.tap(find.byTooltip('Delete note'));
    await tester.pumpAndSettle();
    expect(find.text('Delete Note'), findsOneWidget);
    await tester.tap(find.text('Delete'));
    await tester.pumpAndSettle();

    expect(find.text('Your notebook is empty'), findsOneWidget);
  });

  testWidgets('Bottom navigation switches to Favorites and Settings + Dark Mode',
      (WidgetTester tester) async {
    final harness = await _buildTestHarness();
    addTearDown(() {
      harness.homeViewModel.dispose();
      harness.settingsViewModel.dispose();
      harness.service.dispose();
    });

    await tester.pumpWidget(harness.app);
    await tester.pumpAndSettle();

    // Switch to Favorites tab (bottom nav item)
    await tester.tap(find.text('Favorites').last);
    await tester.pumpAndSettle();
    expect(find.text('1 favorite sheet saved'), findsOneWidget);
    expect(find.text('Notebook Architecture'), findsOneWidget);

    // Switch to Settings tab
    await tester.tap(find.text('Settings'));
    await tester.pumpAndSettle();
    expect(find.text('Appearance'), findsOneWidget);
    expect(find.text('Light Mode'), findsOneWidget);
    expect(find.text('Dark Mode'), findsOneWidget);

    // Switch to Dark Mode and verify ThemeExtension colors update
    await tester.tap(find.text('Dark Mode'));
    await tester.pumpAndSettle();
    expect(harness.settingsViewModel.state.themeMode, ThemeMode.dark);
    final settingsContext = tester.element(find.text('Appearance'));
    expect(PaperColors.of(settingsContext).background, PaperColors.dark.background);
  });

  testWidgets('Layout holds without overflow on narrow 320px and tablet 800px widths',
      (WidgetTester tester) async {
    final harness = await _buildTestHarness();
    addTearDown(() {
      harness.homeViewModel.dispose();
      harness.settingsViewModel.dispose();
      harness.service.dispose();
    });

    // Narrow phone viewport
    await tester.binding.setSurfaceSize(const Size(320, 640));
    await tester.pumpWidget(harness.app);
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);

    // Wide tablet viewport
    await tester.binding.setSurfaceSize(const Size(800, 1024));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);

    // Reset viewport
    await tester.binding.setSurfaceSize(null);
  });

  testWidgets('Search screen filters notes and shows no-results state',
      (WidgetTester tester) async {
    final harness = await _buildTestHarness();
    addTearDown(() {
      harness.homeViewModel.dispose();
      harness.settingsViewModel.dispose();
      harness.service.dispose();
    });

    await tester.pumpWidget(harness.app);
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('Open search and filters'));
    await tester.pumpAndSettle();

    expect(find.text('Search Notes'), findsOneWidget);
    expect(find.text('Find any paper note'), findsOneWidget);

    await tester.enterText(find.byType(TextField), 'Typography');
    await tester.pumpAndSettle();
    expect(find.text('Weekend Reading List'), findsOneWidget);
    expect(find.text('1 result'), findsOneWidget);

    await tester.enterText(find.byType(TextField), 'nonexistent_keyword_xyz');
    await tester.pumpAndSettle();
    expect(find.text('No matching notes'), findsOneWidget);
  });

  testWidgets('FoldedPaperCard corner gesture animates without errors',
      (WidgetTester tester) async {
    final harness = await _buildTestHarness();
    addTearDown(() {
      harness.homeViewModel.dispose();
      harness.settingsViewModel.dispose();
      harness.service.dispose();
    });

    await tester.pumpWidget(harness.app);
    await tester.pumpAndSettle();

    await tester.drag(find.byType(CustomScrollView).first, const Offset(0, -240));
    await tester.pumpAndSettle();

    final corner = find.bySemanticsLabel('Lift paper corner').first;
    await tester.drag(corner, const Offset(-20, -20));
    await tester.pump(const Duration(milliseconds: 160));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });

  testWidgets('PageView horizontal swipe and glass bottom nav drag switch tabs',
      (WidgetTester tester) async {
    final harness = await _buildTestHarness();
    addTearDown(() {
      harness.homeViewModel.dispose();
      harness.settingsViewModel.dispose();
      harness.service.dispose();
    });

    await tester.pumpWidget(harness.app);
    await tester.pumpAndSettle();

    // Swipe PageView left to move from Home -> Favorites
    await tester.drag(find.byType(PageView), const Offset(-500, 0));
    await tester.pumpAndSettle();
    expect(find.text('1 favorite sheet saved'), findsOneWidget);

    // Swipe PageView left again to move from Favorites -> Settings
    await tester.drag(find.byType(PageView), const Offset(-500, 0));
    await tester.pumpAndSettle();
    expect(find.text('Appearance'), findsOneWidget);

    // Drag across the floating glass bottom nav pill back to the left (Home)
    final glassPill = find.descendant(
      of: find.byType(CustomBottomNavigation),
      matching: find.byType(BackdropFilter),
    );
    final pillBox = tester.getRect(glassPill);
    await tester.dragFrom(
      Offset(pillBox.right - 40, pillBox.center.dy),
      Offset(-(pillBox.width - 80), 0),
    );
    await tester.pumpAndSettle();
    expect(find.text('My Notes'), findsOneWidget);
  });
}
