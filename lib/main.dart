import 'package:firebase_core/firebase_core.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:material_ui/material_ui.dart';
import 'package:noteapps_ahmaddev02/data/repositories/note_repository.dart';
import 'package:noteapps_ahmaddev02/data/repositories/settings_repository.dart';
import 'package:noteapps_ahmaddev02/data/services/connectivity_service.dart';
import 'package:noteapps_ahmaddev02/data/services/firestore_note_service.dart';
import 'package:noteapps_ahmaddev02/data/services/preferences_service.dart';
import 'package:noteapps_ahmaddev02/firebase_options.dart';
import 'package:noteapps_ahmaddev02/ui/core/theme/app_theme.dart';
import 'package:noteapps_ahmaddev02/ui/features/app_shell/app_shell.dart';
import 'package:noteapps_ahmaddev02/ui/features/home/view_models/home_view_model.dart';
import 'package:noteapps_ahmaddev02/ui/features/settings/view_models/settings_view_model.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await dotenv.load(fileName: '.env');
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  final preferencesService = PreferencesService();
  final settingsRepository = SettingsRepository(
    preferencesService: preferencesService,
  );
  final settingsViewModel = SettingsViewModel(repository: settingsRepository);
  await settingsViewModel.load();

  final noteRepository = NoteRepository(service: FirestoreNoteService());
  final connectivityService = ConnectivityService();
  final homeViewModel = HomeViewModel(
    noteRepository: noteRepository,
    connectivityService: connectivityService,
    settingsViewModel: settingsViewModel,
  );

  runApp(
    PaperNotesApp(
      noteRepository: noteRepository,
      settingsViewModel: settingsViewModel,
      homeViewModel: homeViewModel,
    ),
  );
}

/// Root widget for Paper Notes supporting Light, Dark, and System themes.
class PaperNotesApp extends StatelessWidget {
  const PaperNotesApp({
    super.key,
    required this.noteRepository,
    required this.settingsViewModel,
    required this.homeViewModel,
  });

  final NoteRepository noteRepository;
  final SettingsViewModel settingsViewModel;
  final HomeViewModel homeViewModel;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: settingsViewModel,
      builder: (context, _) {
        return MaterialApp(
          title: 'Paper Notes',
          debugShowCheckedModeBanner: false,
          theme: AppTheme.light(),
          darkTheme: AppTheme.dark(),
          themeMode: settingsViewModel.state.themeMode,
          themeAnimationDuration: const Duration(milliseconds: 240),
          home: AppShell(
            homeViewModel: homeViewModel,
            noteRepository: noteRepository,
            settingsViewModel: settingsViewModel,
          ),
        );
      },
    );
  }
}
