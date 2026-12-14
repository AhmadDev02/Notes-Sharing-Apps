import 'package:material_symbols_icons/symbols.dart';
import 'package:material_ui/material_ui.dart';
import 'package:noteapps_ahmaddev02/data/repositories/note_repository.dart';
import 'package:noteapps_ahmaddev02/domain/models/note_model.dart';
import 'package:noteapps_ahmaddev02/ui/core/theme/paper_colors.dart';
import 'package:noteapps_ahmaddev02/ui/core/theme/paper_typography.dart';
import 'package:noteapps_ahmaddev02/ui/core/widgets/custom_app_bar.dart';
import 'package:noteapps_ahmaddev02/ui/core/widgets/empty_state_widget.dart';
import 'package:noteapps_ahmaddev02/ui/core/widgets/filter_chip_widget.dart';
import 'package:noteapps_ahmaddev02/ui/core/widgets/search_bar_widget.dart';
import 'package:noteapps_ahmaddev02/ui/features/detail/views/note_detail_screen.dart';
import 'package:noteapps_ahmaddev02/ui/features/home/view_models/home_view_model.dart';
import 'package:noteapps_ahmaddev02/ui/features/home/views/home_screen.dart';
import 'package:noteapps_ahmaddev02/ui/features/search/view_models/search_view_model.dart';
import 'package:noteapps_ahmaddev02/ui/features/settings/view_models/settings_view_model.dart';

/// Dedicated Search Screen supporting title/content/category search and recent queries.
class SearchScreen extends StatefulWidget {
  const SearchScreen({
    super.key,
    required this.noteRepository,
    required this.homeViewModel,
    required this.settingsViewModel,
  });

  final NoteRepository noteRepository;
  final HomeViewModel homeViewModel;
  final SettingsViewModel settingsViewModel;

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  late final SearchViewModel _viewModel;
  final TextEditingController _controller = TextEditingController();
  final FocusNode _focusNode = FocusNode();

  @override
  void initState() {
    super.initState();
    _viewModel = SearchViewModel(
      noteRepository: widget.noteRepository,
      homeViewModel: widget.homeViewModel,
      settingsViewModel: widget.settingsViewModel,
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    _focusNode.dispose();
    _viewModel.dispose();
    super.dispose();
  }

  void _applyRecentSearch(String query) {
    _controller.text = query;
    _controller.selection = TextSelection.collapsed(offset: query.length);
    _viewModel.setQuery(query);
  }

  Future<void> _openNote(NoteModel note) async {
    if (_viewModel.query.trim().isNotEmpty) {
      await _viewModel.commitSearch(_viewModel.query);
    }
    if (!mounted) return;
    await Navigator.of(context).push<void>(
      MaterialPageRoute<void>(
        builder: (context) => NoteDetailScreen(
          initialNote: note,
          noteRepository: widget.noteRepository,
          settingsViewModel: widget.settingsViewModel,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final colors = PaperColors.of(context);

    return Scaffold(
      backgroundColor: colors.background,
      appBar: const CustomAppBar(title: 'Search Notes'),
      body: SafeArea(
        child: ListenableBuilder(
          listenable: _viewModel,
          builder: (context, _) {
            final results = _viewModel.results;
            final hasCriteria = _viewModel.query.trim().isNotEmpty ||
                _viewModel.selectedCategory != null;

            return CustomScrollView(
              slivers: <Widget>[
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(20, 8, 20, 0),
                  sliver: SliverToBoxAdapter(
                    child: SearchBarWidget(
                      controller: _controller,
                      focusNode: _focusNode,
                      autofocus: true,
                      hintText: 'Search by title, content, or category...',
                      onChanged: _viewModel.setQuery,
                      onSubmitted: _viewModel.commitSearch,
                    ),
                  ),
                ),
                SliverPadding(
                  padding: const EdgeInsets.only(top: 14),
                  sliver: SliverToBoxAdapter(
                    child: SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      padding: const EdgeInsets.symmetric(horizontal: 20),
                      child: Row(
                        children: NoteModel.presetCategories.map((category) {
                          return Padding(
                            padding: const EdgeInsets.only(right: 8),
                            child: FilterChipWidget(
                              label: category,
                              selected: _viewModel.selectedCategory == category,
                              onTap: () => _viewModel.setCategory(category),
                            ),
                          );
                        }).toList(),
                      ),
                    ),
                  ),
                ),
                if (!hasCriteria) ...<Widget>[
                  if (_viewModel.recentSearches.isNotEmpty)
                    SliverPadding(
                      padding: const EdgeInsets.fromLTRB(20, 22, 20, 0),
                      sliver: SliverToBoxAdapter(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: <Widget>[
                            Row(
                              children: <Widget>[
                                Text(
                                  'Recent Searches',
                                  style: PaperTypography.noteTitle(
                                    colors.textPrimary,
                                  ),
                                ),
                                const Spacer(),
                                TextButton(
                                  onPressed: _viewModel.clearRecentSearches,
                                  child: const Text('Clear'),
                                ),
                              ],
                            ),
                            const SizedBox(height: 10),
                            Wrap(
                              spacing: 8,
                              runSpacing: 8,
                              children: _viewModel.recentSearches.map((item) {
                                return FilterChipWidget(
                                  label: item,
                                  icon: Symbols.history_rounded,
                                  selected: false,
                                  onTap: () => _applyRecentSearch(item),
                                );
                              }).toList(),
                            ),
                          ],
                        ),
                      ),
                    ),
                  const SliverFillRemaining(
                    hasScrollBody: false,
                    child: EmptyStateWidget(
                      icon: Symbols.search_rounded,
                      title: 'Find any paper note',
                      message:
                          'Enter a keyword or pick a category chip above to search titles and contents.',
                    ),
                  ),
                ] else if (results.isEmpty)
                  SliverFillRemaining(
                    hasScrollBody: false,
                    child: EmptyStateWidget(
                      icon: Symbols.search_off_rounded,
                      title: 'No matching notes',
                      message: _viewModel.query.trim().isNotEmpty
                          ? 'No notes matched "${_viewModel.query.trim()}". Try another keyword or reset the category filter.'
                          : 'No notes found in the ${_viewModel.selectedCategory} category.',
                      actionLabel: 'Clear Search',
                      onAction: () {
                        _controller.clear();
                        _viewModel.setQuery('');
                        if (_viewModel.selectedCategory != null) {
                          _viewModel.setCategory(_viewModel.selectedCategory);
                        }
                      },
                    ),
                  )
                else
                  SliverPadding(
                    padding: const EdgeInsets.fromLTRB(20, 20, 20, 32),
                    sliver: SliverToBoxAdapter(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          Text(
                            '${results.length} ${results.length == 1 ? 'result' : 'results'}',
                            style: PaperTypography.caption(colors.textSecondary),
                          ),
                          const SizedBox(height: 12),
                          ResponsiveNotesCollection(
                            notes: results,
                            viewMode: widget.settingsViewModel.state.viewMode,
                            onOpenNote: _openNote,
                            onToggleFavorite:
                                widget.homeViewModel.toggleFavorite,
                            onTogglePin: widget.homeViewModel.togglePin,
                          ),
                        ],
                      ),
                    ),
                  ),
              ],
            );
          },
        ),
      ),
    );
  }
}
