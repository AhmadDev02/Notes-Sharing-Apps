import 'dart:math' as math;

import 'package:material_symbols_icons/symbols.dart';
import 'package:material_ui/material_ui.dart';
import 'package:noteapps_ahmaddev02/data/repositories/note_repository.dart';
import 'package:noteapps_ahmaddev02/domain/models/note_model.dart';
import 'package:noteapps_ahmaddev02/ui/core/theme/paper_colors.dart';
import 'package:noteapps_ahmaddev02/ui/core/theme/paper_typography.dart';
import 'package:noteapps_ahmaddev02/ui/core/widgets/confirmation_dialog.dart';
import 'package:noteapps_ahmaddev02/ui/core/widgets/custom_floating_action_button.dart';
import 'package:noteapps_ahmaddev02/ui/core/widgets/empty_state_widget.dart';
import 'package:noteapps_ahmaddev02/ui/core/widgets/error_state_widget.dart';
import 'package:noteapps_ahmaddev02/ui/core/widgets/filter_chip_widget.dart';
import 'package:noteapps_ahmaddev02/ui/core/widgets/loading_widget.dart';
import 'package:noteapps_ahmaddev02/ui/core/widgets/paper_decorations.dart';
import 'package:noteapps_ahmaddev02/ui/core/widgets/paper_fold/folded_paper_card.dart';
import 'package:noteapps_ahmaddev02/ui/core/widgets/paper_fold/paper_fold_painter.dart';
import 'package:noteapps_ahmaddev02/ui/core/widgets/paper_fold/paper_surface.dart';
import 'package:noteapps_ahmaddev02/ui/core/widgets/search_bar_widget.dart';
import 'package:noteapps_ahmaddev02/ui/features/detail/views/note_detail_screen.dart';
import 'package:noteapps_ahmaddev02/ui/features/editor/views/note_editor_screen.dart';
import 'package:noteapps_ahmaddev02/ui/features/home/view_models/home_view_model.dart';
import 'package:noteapps_ahmaddev02/ui/features/search/views/search_screen.dart';
import 'package:noteapps_ahmaddev02/ui/features/settings/view_models/settings_view_model.dart';

/// Main Digital Paper Notebook Home Screen.
class HomeScreen extends StatefulWidget {
  const HomeScreen({
    super.key,
    required this.homeViewModel,
    required this.noteRepository,
    required this.settingsViewModel,
    required this.onOpenSettings,
  });

  final HomeViewModel homeViewModel;
  final NoteRepository noteRepository;
  final SettingsViewModel settingsViewModel;
  final VoidCallback onOpenSettings;

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen>
    with AutomaticKeepAliveClientMixin {
  final TextEditingController _searchController = TextEditingController();

  @override
  bool get wantKeepAlive => true;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _openEditor([NoteModel? note]) async {
    await Navigator.of(context).push<void>(
      _paperPageRoute(
        NoteEditorScreen(
          noteRepository: widget.noteRepository,
          settingsViewModel: widget.settingsViewModel,
          initialNote: note,
        ),
      ),
    );
  }

  Future<void> _openDetail(NoteModel note) async {
    await Navigator.of(context).push<void>(
      _paperPageRoute(
        NoteDetailScreen(
          initialNote: note,
          noteRepository: widget.noteRepository,
          settingsViewModel: widget.settingsViewModel,
        ),
      ),
    );
  }

  Future<void> _openSearch() async {
    await Navigator.of(context).push<void>(
      _paperPageRoute(
        SearchScreen(
          noteRepository: widget.noteRepository,
          homeViewModel: widget.homeViewModel,
          settingsViewModel: widget.settingsViewModel,
        ),
      ),
    );
  }

  PageRoute<T> _paperPageRoute<T>(Widget child) {
    return PageRouteBuilder<T>(
      transitionDuration: const Duration(milliseconds: 280),
      reverseTransitionDuration: const Duration(milliseconds: 240),
      pageBuilder: (context, animation, secondaryAnimation) => child,
      transitionsBuilder: (context, animation, secondaryAnimation, child) {
        final disableAnimations =
            MediaQuery.maybeDisableAnimationsOf(context) ?? false;
        if (disableAnimations) return child;
        final curved = CurvedAnimation(
          parent: animation,
          curve: Curves.easeOutCubic,
        );
        return FadeTransition(
          opacity: curved,
          child: SlideTransition(
            position: Tween<Offset>(
              begin: const Offset(0, 0.04),
              end: Offset.zero,
            ).animate(curved),
            child: child,
          ),
        );
      },
    );
  }

  Future<void> _confirmDelete(NoteModel note) async {
    final confirmed = await ConfirmationDialog.show(
      context,
      title: 'Delete Note',
      message:
          'Remove "${note.title.isEmpty ? 'Untitled note' : note.title}" from your notebook?',
      confirmLabel: 'Delete',
      cancelLabel: 'Keep Note',
      isDestructive: true,
    );
    if (!confirmed || !mounted) return;
    try {
      await widget.homeViewModel.deleteNote(note);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Note deleted.')),
      );
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Could not delete note. Please try again.'),
        ),
      );
    }
  }

  Future<void> _showQuickActions(NoteModel note) async {
    final colors = PaperColors.of(context);
    await showModalBottomSheet<void>(
      context: context,
      backgroundColor: colors.paperSurface,
      shape: RoundedRectangleBorder(
        borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
        side: BorderSide(color: colors.border),
      ),
      builder: (sheetContext) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Center(
                  child: Container(
                    width: 40,
                    height: 4,
                    decoration: BoxDecoration(
                      color: colors.border,
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),
                const SizedBox(height: 14),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 8),
                  child: Text(
                    note.title.trim().isEmpty ? 'Untitled note' : note.title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: PaperTypography.noteTitle(colors.textPrimary),
                  ),
                ),
                const SizedBox(height: 8),
                ListTile(
                  leading: Icon(
                    Symbols.keep_rounded,
                    fill: note.isPinned ? 1.0 : 0.0,
                    color: colors.primaryText,
                  ),
                  title: Text(note.isPinned ? 'Unpin note' : 'Pin note'),
                  onTap: () {
                    Navigator.of(sheetContext).pop();
                    widget.homeViewModel.togglePin(note);
                  },
                ),
                ListTile(
                  leading: Icon(
                    Symbols.star_rounded,
                    fill: note.isFavorite ? 1.0 : 0.0,
                    color: colors.starGold,
                  ),
                  title: Text(
                    note.isFavorite
                        ? 'Remove from favorites'
                        : 'Add to favorites',
                  ),
                  onTap: () {
                    Navigator.of(sheetContext).pop();
                    widget.homeViewModel.toggleFavorite(note);
                  },
                ),
                ListTile(
                  leading: Icon(
                    Symbols.edit_rounded,
                    color: colors.textPrimary,
                  ),
                  title: const Text('Edit note'),
                  onTap: () {
                    Navigator.of(sheetContext).pop();
                    _openEditor(note);
                  },
                ),
                ListTile(
                  leading: Icon(
                    Symbols.delete_rounded,
                    color: colors.dangerText,
                  ),
                  title: Text(
                    'Delete note',
                    style: TextStyle(color: colors.dangerText),
                  ),
                  onTap: () {
                    Navigator.of(sheetContext).pop();
                    _confirmDelete(note);
                  },
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    final colors = PaperColors.of(context);
    final brightness = Theme.of(context).brightness;

    return Scaffold(
      backgroundColor: colors.background,
      floatingActionButton: Padding(
        padding: const EdgeInsets.only(bottom: 4),
        child: CustomFloatingActionButton(
          onPressed: () => _openEditor(),
        ),
      ),
      body: Stack(
        children: <Widget>[
          // Decorative top-right curled page peel matching the physical notebook look.
          Positioned(
            top: 0,
            right: 0,
            left: 0,
            height: 176,
            child: IgnorePointer(
              child: CustomPaint(
                painter: TopRightPagePeelPainter(
                  paperColor: colors.paperSurface,
                  foldColor: colors.paperFold,
                  underlayColor: colors.primarySoft,
                  shadowColor: colors.paperShadow,
                  brightness: brightness,
                ),
              ),
            ),
          ),
          SafeArea(
            bottom: false,
            child: ListenableBuilder(
              listenable: widget.homeViewModel,
              builder: (context, _) {
                final vm = widget.homeViewModel;
                final notes = vm.filteredNotes;

                return RefreshIndicator(
                  onRefresh: vm.refresh,
                  color: colors.primaryAction,
                  backgroundColor: colors.paperSurface,
                  child: CustomScrollView(
                    physics: const AlwaysScrollableScrollPhysics(),
                    slivers: <Widget>[
                      SliverPadding(
                        padding: const EdgeInsets.fromLTRB(20, 12, 20, 0),
                        sliver: SliverToBoxAdapter(
                          child: _HomeHeader(
                            onOpenSettings: widget.onOpenSettings,
                          ),
                        ),
                      ),
                      if (!vm.isOnline)
                        SliverPadding(
                          padding: const EdgeInsets.fromLTRB(20, 12, 20, 0),
                          sliver: SliverToBoxAdapter(
                            child: _OfflineBanner(onRetry: vm.refresh),
                          ),
                        ),
                      SliverPadding(
                        padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
                        sliver: SliverToBoxAdapter(
                          child: SearchBarWidget(
                            controller: _searchController,
                            onChanged: vm.setSearchQuery,
                            onFilterTap: _openSearch,
                          ),
                        ),
                      ),
                      SliverPadding(
                        padding: const EdgeInsets.fromLTRB(0, 14, 0, 0),
                        sliver: SliverToBoxAdapter(
                          child: _FilterChipsRow(
                            selectedFilter: vm.selectedFilter,
                            totalCount: vm.totalCount,
                            favoriteCount: vm.favoriteCount,
                            pinnedCount: vm.pinnedCount,
                            onSelect: vm.setFilter,
                          ),
                        ),
                      ),
                      SliverPadding(
                        padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
                        sliver: SliverToBoxAdapter(
                          child: _NotesOverviewSheet(
                            totalNotes: vm.totalCount,
                            pinnedNotes: vm.pinnedCount,
                            viewMode: vm.viewMode,
                            onToggleViewMode: () {
                              final next = vm.viewMode == NoteViewMode.grid
                                  ? NoteViewMode.list
                                  : NoteViewMode.grid;
                              widget.settingsViewModel.setViewMode(next);
                            },
                          ),
                        ),
                      ),
                      if (vm.isLoading)
                        const SliverPadding(
                          padding: EdgeInsets.fromLTRB(20, 18, 20, 110),
                          sliver: SliverToBoxAdapter(
                            child: LoadingWidget(),
                          ),
                        )
                      else if (vm.errorMessage != null && vm.allNotes.isEmpty)
                        SliverPadding(
                          padding: const EdgeInsets.fromLTRB(20, 18, 20, 110),
                          sliver: SliverToBoxAdapter(
                            child: ErrorStateWidget(
                              title: 'Could not open notebook',
                              message: vm.errorMessage!,
                              onRetry: vm.retry,
                            ),
                          ),
                        )
                      else if (notes.isEmpty) ...<Widget>[
                        SliverPadding(
                          padding: const EdgeInsets.fromLTRB(20, 18, 20, 0),
                          sliver: SliverToBoxAdapter(
                            child: _CreateNewNoteCard(
                              onTap: () => _openEditor(),
                              compactHorizontal: true,
                            ),
                          ),
                        ),
                        SliverPadding(
                          padding: const EdgeInsets.fromLTRB(20, 8, 20, 110),
                          sliver: SliverToBoxAdapter(
                            child: EmptyStateWidget(
                              icon: vm.searchQuery.isNotEmpty
                                  ? Symbols.search_off_rounded
                                  : Symbols.note_add_rounded,
                              title: vm.searchQuery.isNotEmpty
                                  ? 'No matching paper sheets'
                                  : _emptyTitleForFilter(vm.selectedFilter),
                              message: vm.searchQuery.isNotEmpty
                                  ? 'Try another keyword or clear your current search filter.'
                                  : _emptyMessageForFilter(vm.selectedFilter),
                              actionLabel: vm.searchQuery.isNotEmpty
                                  ? 'Clear Search'
                                  : 'Write First Note',
                              onAction: vm.searchQuery.isNotEmpty
                                  ? () {
                                      _searchController.clear();
                                      vm.setSearchQuery('');
                                    }
                                  : () => _openEditor(),
                            ),
                          ),
                        ),
                      ] else
                        SliverPadding(
                          padding: const EdgeInsets.fromLTRB(20, 18, 20, 120),
                          sliver: SliverToBoxAdapter(
                            child: ResponsiveNotesCollection(
                              notes: notes,
                              viewMode: vm.viewMode,
                              onOpenNote: _openDetail,
                              onLongPressNote: _showQuickActions,
                              onToggleFavorite: vm.toggleFavorite,
                              onTogglePin: vm.togglePin,
                              trailingWidget: _CreateNewNoteCard(
                                onTap: () => _openEditor(),
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  String _emptyTitleForFilter(NoteFilter filter) {
    switch (filter) {
      case NoteFilter.all:
        return 'Your notebook is empty';
      case NoteFilter.favorites:
        return 'No favorite sheets yet';
      case NoteFilter.pinned:
        return 'No pinned notes yet';
      case NoteFilter.recent:
        return 'No recent notes';
    }
  }

  String _emptyMessageForFilter(NoteFilter filter) {
    switch (filter) {
      case NoteFilter.all:
        return 'Tap "Create New Note" above to start writing on a fresh sheet of paper.';
      case NoteFilter.favorites:
        return 'Tap the star on any note sheet to keep it in your favorites.';
      case NoteFilter.pinned:
        return 'Pin important notes so they stay right at the top of your notebook.';
      case NoteFilter.recent:
        return 'Notes updated within the past 7 days will appear here.';
    }
  }
}

class _HomeHeader extends StatelessWidget {
  const _HomeHeader({
    required this.onOpenSettings,
  });

  final VoidCallback onOpenSettings;

  @override
  Widget build(BuildContext context) {
    final colors = PaperColors.of(context);

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Stack(
                clipBehavior: Clip.none,
                children: <Widget>[
                  Positioned(
                    left: -6,
                    top: -4,
                    child: SizedBox(
                      width: 18,
                      height: 15,
                      child: CustomPaint(
                        painter: HandDrawnRaysPainter(color: colors.textPrimary),
                      ),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.only(left: 10, top: 2),
                    child: Transform.rotate(
                      angle: -0.025,
                      alignment: Alignment.centerLeft,
                      child: Text(
                        'My Notes',
                        style: PaperTypography.mainHeading(colors.textPrimary),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 2),
              Padding(
                padding: const EdgeInsets.only(left: 12),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: <Widget>[
                    Flexible(
                      child: Transform.rotate(
                        angle: -0.018,
                        alignment: Alignment.centerLeft,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisSize: MainAxisSize.min,
                          children: <Widget>[
                            Text(
                              'Capture your thoughts',
                              style: PaperTypography.handwrittenSubtitle(
                                colors.textPrimary.withValues(alpha: 0.85),
                              ),
                            ),
                            const SizedBox(height: 1),
                            SizedBox(
                              width: 150,
                              height: 6,
                              child: CustomPaint(
                                painter: HandDrawnUnderlinePainter(
                                  color: colors.primary.withValues(alpha: 0.45),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(width: 6),
                    Icon(
                      Symbols.auto_awesome_rounded,
                      size: 20,
                      fill: 1.0,
                      color: colors.starGold,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(width: 12),
        Tooltip(
          message: 'Open settings',
          child: Material(
            color: colors.paperSurface,
            elevation: 2,
            shadowColor: colors.paperShadow,
            shape: CircleBorder(
              side: BorderSide(color: colors.border),
            ),
            child: InkWell(
              onTap: onOpenSettings,
              customBorder: const CircleBorder(),
              child: SizedBox(
                width: 48,
                height: 48,
                child: Icon(
                  Symbols.settings_rounded,
                  color: colors.textPrimary,
                  size: 22,
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _OfflineBanner extends StatelessWidget {
  const _OfflineBanner({required this.onRetry});

  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final colors = PaperColors.of(context);
    return PaperSurface(
      color: colors.paperSecondary,
      borderRadius: 14,
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      showShadow: false,
      child: Row(
        children: <Widget>[
          Icon(Symbols.cloud_off_rounded, size: 18, color: colors.warningText),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              'Offline mode. Changes sync automatically once reconnected.',
              style: PaperTypography.caption(colors.textPrimary),
            ),
          ),
          TextButton(
            onPressed: onRetry,
            child: const Text('Retry'),
          ),
        ],
      ),
    );
  }
}

class _FilterChipsRow extends StatelessWidget {
  const _FilterChipsRow({
    required this.selectedFilter,
    required this.totalCount,
    required this.favoriteCount,
    required this.pinnedCount,
    required this.onSelect,
  });

  final NoteFilter selectedFilter;
  final int totalCount;
  final int favoriteCount;
  final int pinnedCount;
  final ValueChanged<NoteFilter> onSelect;

  IconData _iconFor(NoteFilter filter) {
    switch (filter) {
      case NoteFilter.all:
        return Symbols.grid_view_rounded;
      case NoteFilter.favorites:
        return Symbols.star_rounded;
      case NoteFilter.pinned:
        return Symbols.keep_rounded;
      case NoteFilter.recent:
        return Symbols.schedule_rounded;
    }
  }

  int? _countFor(NoteFilter filter) {
    switch (filter) {
      case NoteFilter.all:
        return totalCount;
      case NoteFilter.favorites:
        return favoriteCount;
      case NoteFilter.pinned:
        return pinnedCount;
      case NoteFilter.recent:
        return null;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final textScale = MediaQuery.textScalerOf(context).scale(1.0);
          final canJustify = constraints.maxWidth >= 330 && textScale <= 1.2;

          final chips = NoteFilter.values.map((filter) {
            final isSelected = selectedFilter == filter;
            return FilterChipWidget(
              label: filter.label,
              icon: _iconFor(filter),
              iconFill: isSelected ? 1.0 : 0.0,
              selected: isSelected,
              count: _countFor(filter),
              onTap: () => onSelect(filter),
            );
          }).toList();

          if (!canJustify) {
            return SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: <Widget>[
                  for (int i = 0; i < chips.length; i++) ...<Widget>[
                    chips[i],
                    if (i < chips.length - 1) const SizedBox(width: 8),
                  ],
                ],
              ),
            );
          }

          return Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: chips,
          );
        },
      ),
    );
  }
}

class _NotesOverviewSheet extends StatelessWidget {
  const _NotesOverviewSheet({
    required this.totalNotes,
    required this.pinnedNotes,
    required this.viewMode,
    required this.onToggleViewMode,
  });

  final int totalNotes;
  final int pinnedNotes;
  final NoteViewMode viewMode;
  final VoidCallback onToggleViewMode;

  @override
  Widget build(BuildContext context) {
    final colors = PaperColors.of(context);
    final brightness = Theme.of(context).brightness;

    return CustomPaint(
      painter: PaperFoldPainter(
        foldProgress: 0.22,
        surfaceColor: colors.paperSurface,
        foldColor: colors.paperFold,
        foldBackColor: colors.paperFoldBack,
        borderColor: colors.border,
        shadowColor: colors.paperShadow,
        brightness: brightness,
        cornerRadius: 16,
        baseFoldSize: 18,
        maxExtraFold: 8,
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(12, 14, 18, 14),
        child: Row(
          children: <Widget>[
            // Punched spiral holes strip along the left edge.
            Column(
              mainAxisSize: MainAxisSize.min,
              children: List<Widget>.generate(4, (index) {
                return Container(
                  width: 6,
                  height: 6,
                  margin: const EdgeInsets.symmetric(vertical: 3.5),
                  decoration: BoxDecoration(
                    color: colors.background,
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: colors.border,
                      width: 0.8,
                    ),
                  ),
                );
              }),
            ),
            const SizedBox(width: 10),
            Container(
              width: 46,
              height: 50,
              decoration: BoxDecoration(
                color: colors.primarySoft,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: colors.border),
              ),
              child: Icon(
                Symbols.book_2_rounded,
                size: 26,
                color: colors.primaryText,
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Wrap(
                spacing: 16,
                runSpacing: 8,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: <Widget>[
                  _OverviewMetric(
                    label: 'Total Notes',
                    value: '$totalNotes',
                  ),
                  Container(
                    width: 1,
                    height: 30,
                    color: colors.border,
                  ),
                  _OverviewMetric(
                    label: 'Pinned',
                    value: '$pinnedNotes',
                    leadingIcon: Icon(
                      Symbols.keep_rounded,
                      size: 16,
                      fill: 1.0,
                      color: colors.primaryText,
                    ),
                  ),
                ],
              ),
            ),
            Tooltip(
              message: viewMode == NoteViewMode.grid
                  ? 'Switch to list layout'
                  : 'Switch to grid layout',
              child: IconButton(
                onPressed: onToggleViewMode,
                icon: Icon(
                  viewMode == NoteViewMode.grid
                      ? Symbols.view_agenda_rounded
                      : Symbols.grid_view_rounded,
                  color: colors.textPrimary,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _OverviewMetric extends StatelessWidget {
  const _OverviewMetric({
    required this.label,
    required this.value,
    this.leadingIcon,
  });

  final String label;
  final String value;
  final Widget? leadingIcon;

  @override
  Widget build(BuildContext context) {
    final colors = PaperColors.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        Text(
          label,
          style: PaperTypography.caption(colors.textSecondary),
        ),
        const SizedBox(height: 2),
        Row(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            if (leadingIcon != null) ...<Widget>[
              leadingIcon!,
              const SizedBox(width: 4),
            ],
            Text(
              value,
              style: PaperTypography.noteTitle(colors.textPrimary).copyWith(
                fontSize: 22,
                height: 1.05,
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _CreateNewNoteCard extends StatelessWidget {
  const _CreateNewNoteCard({
    required this.onTap,
    this.compactHorizontal = false,
  });

  final VoidCallback onTap;
  final bool compactHorizontal;

  @override
  Widget build(BuildContext context) {
    final colors = PaperColors.of(context);

    return Semantics(
      button: true,
      label: 'Create New Note. Start writing your next idea.',
      child: Material(
        color: colors.paperSurface.withValues(alpha: 0.72),
        borderRadius: BorderRadius.circular(18),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(18),
          child: CustomPaint(
            painter: _DashedBorderPainter(
              color: colors.primary.withValues(alpha: 0.45),
              radius: 18,
            ),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 18),
              child: compactHorizontal
                  ? Row(
                      children: <Widget>[
                        Container(
                          width: 42,
                          height: 42,
                          decoration: BoxDecoration(
                            color: colors.primaryAction,
                            shape: BoxShape.circle,
                          ),
                          child: Icon(
                            Symbols.add_rounded,
                            color: colors.onPrimaryAction,
                            size: 24,
                          ),
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: <Widget>[
                              Text(
                                'Create New Note',
                                style: PaperTypography.noteTitle(
                                  colors.primaryText,
                                ),
                              ),
                              Text(
                                'Start writing your next idea...',
                                style: PaperTypography.caption(
                                  colors.textSecondary,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    )
                  : Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: <Widget>[
                        Container(
                          width: 42,
                          height: 42,
                          decoration: BoxDecoration(
                            color: colors.primaryAction,
                            shape: BoxShape.circle,
                            boxShadow: <BoxShadow>[
                              BoxShadow(
                                color: colors.paperShadow,
                                blurRadius: 8,
                                offset: const Offset(0, 3),
                              ),
                            ],
                          ),
                          child: Icon(
                            Symbols.add_rounded,
                            color: colors.onPrimaryAction,
                            size: 24,
                          ),
                        ),
                        const SizedBox(height: 10),
                        Text(
                          'Create New Note',
                          textAlign: TextAlign.center,
                          style: PaperTypography.noteTitle(colors.primaryText)
                              .copyWith(fontSize: 17),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          'Start writing your next idea...',
                          textAlign: TextAlign.center,
                          style: PaperTypography.caption(colors.textSecondary),
                        ),
                      ],
                    ),
            ),
          ),
        ),
      ),
    );
  }
}

class _DashedBorderPainter extends CustomPainter {
  const _DashedBorderPainter({
    required this.color,
    required this.radius,
  });

  final Color color;
  final double radius;

  @override
  void paint(Canvas canvas, Size size) {
    final rrect = RRect.fromRectAndRadius(
      Offset.zero & size,
      Radius.circular(radius),
    );
    final path = Path()..addRRect(rrect);
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.4;

    const dashWidth = 7.0;
    const dashSpace = 5.0;
    for (final metric in path.computeMetrics()) {
      double distance = 0;
      while (distance < metric.length) {
        final next = math.min(distance + dashWidth, metric.length);
        canvas.drawPath(metric.extractPath(distance, next), paint);
        distance += dashWidth + dashSpace;
      }
    }
  }

  @override
  bool shouldRepaint(covariant _DashedBorderPainter oldDelegate) {
    return oldDelegate.color != color || oldDelegate.radius != radius;
  }
}

/// Responsive layout rendering folded paper cards in 1, 2, or 3 columns without
/// fixed-aspect-ratio clipping, supporting dynamic text scaling safely.
class ResponsiveNotesCollection extends StatelessWidget {
  const ResponsiveNotesCollection({
    super.key,
    required this.notes,
    required this.viewMode,
    required this.onOpenNote,
    this.onLongPressNote,
    this.onToggleFavorite,
    this.onTogglePin,
    this.trailingWidget,
  });

  final List<NoteModel> notes;
  final NoteViewMode viewMode;
  final ValueChanged<NoteModel> onOpenNote;
  final ValueChanged<NoteModel>? onLongPressNote;
  final ValueChanged<NoteModel>? onToggleFavorite;
  final ValueChanged<NoteModel>? onTogglePin;
  final Widget? trailingWidget;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth;
        final textScale = MediaQuery.textScalerOf(context).scale(1.0);

        int columns;
        if (viewMode == NoteViewMode.list || width < 340 || textScale > 1.55) {
          columns = 1;
        } else if (width >= 760) {
          columns = 3;
        } else {
          columns = 2;
        }

        final items = <Widget>[
          for (final note in notes)
            FoldedPaperCard(
              note: note,
              compact: columns == 1,
              onTap: () => onOpenNote(note),
              onLongPress:
                  onLongPressNote == null ? null : () => onLongPressNote!(note),
              onToggleFavorite: onToggleFavorite == null
                  ? null
                  : () => onToggleFavorite!(note),
              onTogglePin:
                  onTogglePin == null ? null : () => onTogglePin!(note),
            ),
          ?trailingWidget,
        ];

        if (columns == 1) {
          return Column(
            children: <Widget>[
              for (int i = 0; i < items.length; i++) ...<Widget>[
                items[i],
                if (i < items.length - 1) const SizedBox(height: 12),
              ],
            ],
          );
        }

        final rows = <Widget>[];
        for (int i = 0; i < items.length; i += columns) {
          final rowChildren = <Widget>[];
          for (int col = 0; col < columns; col++) {
            final index = i + col;
            if (index < items.length) {
              rowChildren.add(Expanded(child: items[index]));
            } else {
              rowChildren.add(const Expanded(child: SizedBox()));
            }
            if (col < columns - 1) {
              rowChildren.add(const SizedBox(width: 12));
            }
          }
          rows.add(
            IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: rowChildren,
              ),
            ),
          );
          if (i + columns < items.length) {
            rows.add(const SizedBox(height: 12));
          }
        }

        return Column(children: rows);
      },
    );
  }
}
