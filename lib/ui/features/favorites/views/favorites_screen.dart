import 'package:material_symbols_icons/symbols.dart';
import 'package:material_ui/material_ui.dart';
import 'package:noteapps_ahmaddev02/data/repositories/note_repository.dart';
import 'package:noteapps_ahmaddev02/domain/models/note_model.dart';
import 'package:noteapps_ahmaddev02/ui/core/theme/paper_colors.dart';
import 'package:noteapps_ahmaddev02/ui/core/theme/paper_typography.dart';
import 'package:noteapps_ahmaddev02/ui/core/widgets/empty_state_widget.dart';
import 'package:noteapps_ahmaddev02/ui/core/widgets/loading_widget.dart';
import 'package:noteapps_ahmaddev02/ui/features/detail/views/note_detail_screen.dart';
import 'package:noteapps_ahmaddev02/ui/features/home/view_models/home_view_model.dart';
import 'package:noteapps_ahmaddev02/ui/features/home/views/home_screen.dart';
import 'package:noteapps_ahmaddev02/ui/features/settings/view_models/settings_view_model.dart';

/// Dedicated Favorites tab displaying starred paper sheets with FoldedPaperCard.
class FavoritesScreen extends StatelessWidget {
  const FavoritesScreen({
    super.key,
    required this.homeViewModel,
    required this.noteRepository,
    required this.settingsViewModel,
    required this.onBrowseAll,
  });

  final HomeViewModel homeViewModel;
  final NoteRepository noteRepository;
  final SettingsViewModel settingsViewModel;
  final VoidCallback onBrowseAll;

  Future<void> _openDetail(BuildContext context, NoteModel note) async {
    await Navigator.of(context).push<void>(
      MaterialPageRoute<void>(
        builder: (context) => NoteDetailScreen(
          initialNote: note,
          noteRepository: noteRepository,
          settingsViewModel: settingsViewModel,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final colors = PaperColors.of(context);

    return Scaffold(
      backgroundColor: colors.background,
      body: SafeArea(
        bottom: false,
        child: ListenableBuilder(
          listenable: homeViewModel,
          builder: (context, _) {
            final favorites = homeViewModel.favoriteNotes;

            return RefreshIndicator(
              onRefresh: homeViewModel.refresh,
              color: colors.primaryAction,
              backgroundColor: colors.paperSurface,
              child: CustomScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                slivers: <Widget>[
                  SliverPadding(
                    padding: const EdgeInsets.fromLTRB(20, 16, 20, 12),
                    sliver: SliverToBoxAdapter(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          Text(
                            'Favorites',
                            style:
                                PaperTypography.mainHeading(colors.textPrimary),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            favorites.isEmpty
                                ? 'Sheets you mark as favorites appear here'
                                : '${favorites.length} favorite ${favorites.length == 1 ? 'sheet' : 'sheets'} saved',
                            style:
                                PaperTypography.body(colors.textSecondary),
                          ),
                        ],
                      ),
                    ),
                  ),
                  if (homeViewModel.isLoading)
                    const SliverPadding(
                      padding: EdgeInsets.fromLTRB(20, 12, 20, 110),
                      sliver: SliverToBoxAdapter(child: LoadingWidget()),
                    )
                  else if (favorites.isEmpty)
                    SliverFillRemaining(
                      hasScrollBody: false,
                      child: Padding(
                        padding: const EdgeInsets.only(bottom: 96),
                        child: EmptyStateWidget(
                          icon: Symbols.star_rounded,
                          title: 'No favorite notes yet',
                          message:
                              'Tap the star icon on any note sheet to keep your most important notes close at hand.',
                          actionLabel: 'Browse All Notes',
                          onAction: onBrowseAll,
                        ),
                      ),
                    )
                  else
                    SliverPadding(
                      padding: const EdgeInsets.fromLTRB(20, 8, 20, 112),
                      sliver: SliverToBoxAdapter(
                        child: ResponsiveNotesCollection(
                          notes: favorites,
                          viewMode: homeViewModel.viewMode,
                          onOpenNote: (note) => _openDetail(context, note),
                          onToggleFavorite: homeViewModel.toggleFavorite,
                          onTogglePin: homeViewModel.togglePin,
                        ),
                      ),
                    ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}
