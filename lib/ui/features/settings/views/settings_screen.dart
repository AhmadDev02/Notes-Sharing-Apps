import 'package:material_symbols_icons/symbols.dart';
import 'package:material_ui/material_ui.dart';
import 'package:noteapps_ahmaddev02/domain/models/note_model.dart';
import 'package:noteapps_ahmaddev02/ui/core/theme/paper_colors.dart';
import 'package:noteapps_ahmaddev02/ui/core/theme/paper_typography.dart';
import 'package:noteapps_ahmaddev02/ui/core/widgets/paper_fold/paper_surface.dart';
import 'package:noteapps_ahmaddev02/ui/core/widgets/settings_tile.dart';
import 'package:noteapps_ahmaddev02/ui/features/settings/view_models/settings_view_model.dart';

/// Minimalist Settings screen controlling Appearance, Preferences, and App Info.
class SettingsScreen extends StatelessWidget {
  const SettingsScreen({
    super.key,
    required this.settingsViewModel,
  });

  final SettingsViewModel settingsViewModel;

  static const String _appVersion = '1.0.0';

  void _showInfoDialog(
    BuildContext context, {
    required String title,
    required String body,
  }) {
    final colors = PaperColors.of(context);
    showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(
          title,
          style: PaperTypography.sectionHeading(colors.textPrimary),
        ),
        content: Text(
          body,
          style: PaperTypography.body(colors.textSecondary),
        ),
        actions: <Widget>[
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: const Text('Close'),
          ),
        ],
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
          listenable: settingsViewModel,
          builder: (context, _) {
            final state = settingsViewModel.state;

            return SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 112),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    'Settings',
                    style: PaperTypography.mainHeading(colors.textPrimary),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Customize your paper notebook experience',
                    style: PaperTypography.body(colors.textSecondary),
                  ),
                  const SizedBox(height: 24),
                  Text(
                    'Appearance',
                    style: PaperTypography.sectionHeading(colors.textPrimary),
                  ),
                  const SizedBox(height: 10),
                  PaperSurface(
                    padding: EdgeInsets.zero,
                    child: Column(
                      children: <Widget>[
                        _ThemeModeTile(
                          icon: Symbols.light_mode_rounded,
                          title: 'Light Mode',
                          subtitle: 'Soft cream paper with warm neutral ink',
                          selected: state.themeMode == ThemeMode.light,
                          onTap: () =>
                              settingsViewModel.setThemeMode(ThemeMode.light),
                        ),
                        Divider(color: colors.border),
                        _ThemeModeTile(
                          icon: Symbols.dark_mode_rounded,
                          title: 'Dark Mode',
                          subtitle: 'Calm evening paper with muted lavender',
                          selected: state.themeMode == ThemeMode.dark,
                          onTap: () =>
                              settingsViewModel.setThemeMode(ThemeMode.dark),
                        ),
                        Divider(color: colors.border),
                        _ThemeModeTile(
                          icon: Symbols.brightness_auto_rounded,
                          title: 'System Default',
                          subtitle: 'Follow your device appearance setting',
                          selected: state.themeMode == ThemeMode.system,
                          onTap: () =>
                              settingsViewModel.setThemeMode(ThemeMode.system),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 24),
                  Text(
                    'Preferences',
                    style: PaperTypography.sectionHeading(colors.textPrimary),
                  ),
                  const SizedBox(height: 10),
                  PaperSurface(
                    padding: EdgeInsets.zero,
                    child: Column(
                      children: <Widget>[
                        SettingsTile(
                          icon: Symbols.sort_rounded,
                          title: 'Default Sorting',
                          subtitle: state.sortOrder.label,
                          bottom: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 12),
                            decoration: BoxDecoration(
                              color: colors.paperSecondary,
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(color: colors.border),
                            ),
                            child: DropdownButtonHideUnderline(
                              child: DropdownButton<NoteSortOrder>(
                                isExpanded: true,
                                value: state.sortOrder,
                                borderRadius: BorderRadius.circular(14),
                                dropdownColor: colors.paperSurface,
                                style: PaperTypography.caption(
                                  colors.textPrimary,
                                ).copyWith(fontSize: 13),
                                onChanged: (value) {
                                  if (value != null) {
                                    settingsViewModel.setSortOrder(value);
                                  }
                                },
                                items: NoteSortOrder.values.map((order) {
                                  return DropdownMenuItem<NoteSortOrder>(
                                    value: order,
                                    child: Text(order.label),
                                  );
                                }).toList(),
                              ),
                            ),
                          ),
                        ),
                        Divider(color: colors.border),
                        SettingsTile(
                          icon: Symbols.grid_view_rounded,
                          title: 'Default Note View',
                          subtitle: state.viewMode == NoteViewMode.grid
                              ? 'Two-column paper grid'
                              : 'Single-column stacked sheets',
                          bottom: SegmentedButton<NoteViewMode>(
                            showSelectedIcon: false,
                            segments: const <ButtonSegment<NoteViewMode>>[
                              ButtonSegment<NoteViewMode>(
                                value: NoteViewMode.grid,
                                label: Text('Grid'),
                              ),
                              ButtonSegment<NoteViewMode>(
                                value: NoteViewMode.list,
                                label: Text('List'),
                              ),
                            ],
                            selected: <NoteViewMode>{state.viewMode},
                            onSelectionChanged: (selection) {
                              if (selection.isNotEmpty) {
                                settingsViewModel.setViewMode(selection.first);
                              }
                            },
                          ),
                        ),
                        Divider(color: colors.border),
                        SettingsTile(
                          icon: Symbols.sync_rounded,
                          title: 'Autosave Notes',
                          subtitle: 'Automatically save edits while writing',
                          onTap: () => settingsViewModel.setAutosaveEnabled(
                            !state.autosaveEnabled,
                          ),
                          trailing: Switch.adaptive(
                            value: state.autosaveEnabled,
                            activeTrackColor: colors.primaryAction,
                            onChanged: settingsViewModel.setAutosaveEnabled,
                          ),
                        ),
                        Divider(color: colors.border),
                        SettingsTile(
                          icon: Symbols.format_align_left_rounded,
                          title: 'Ruled Paper Lines',
                          subtitle: 'Show subtle horizontal lines in editor',
                          onTap: () => settingsViewModel.setRuledLinesEnabled(
                            !state.ruledLinesEnabled,
                          ),
                          trailing: Switch.adaptive(
                            value: state.ruledLinesEnabled,
                            activeTrackColor: colors.primaryAction,
                            onChanged: settingsViewModel.setRuledLinesEnabled,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 24),
                  Text(
                    'Application',
                    style: PaperTypography.sectionHeading(colors.textPrimary),
                  ),
                  const SizedBox(height: 10),
                  PaperSurface(
                    padding: EdgeInsets.zero,
                    child: Column(
                      children: <Widget>[
                        SettingsTile(
                          icon: Symbols.info_rounded,
                          title: 'Application Version',
                          subtitle: 'Paper Notes v$_appVersion',
                        ),
                        Divider(color: colors.border),
                        SettingsTile(
                          icon: Symbols.menu_book_rounded,
                          title: 'About Paper Notes',
                          subtitle: 'Digital paper notebook built with Flutter',
                          trailing: Icon(
                            Symbols.chevron_right_rounded,
                            color: colors.textSecondary,
                          ),
                          onTap: () => _showInfoDialog(
                            context,
                            title: 'About Paper Notes',
                            body:
                                'Paper Notes is a digital notebook designed around physical stationery aesthetics, featuring interactive folded paper corners and cloud note synchronization via Firebase Cloud Firestore.',
                          ),
                        ),
                        Divider(color: colors.border),
                        SettingsTile(
                          icon: Symbols.shield_rounded,
                          title: 'Privacy & Storage',
                          subtitle: 'How notes and preferences are stored',
                          trailing: Icon(
                            Symbols.chevron_right_rounded,
                            color: colors.textSecondary,
                          ),
                          onTap: () => _showInfoDialog(
                            context,
                            title: 'Privacy & Storage',
                            body:
                                'Your notes are stored in your configured Cloud Firestore database ("Notes" collection). Display preferences such as theme mode, sorting, and layout are saved locally on your device using SharedPreferences.',
                          ),
                        ),
                      ],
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

class _ThemeModeTile extends StatelessWidget {
  const _ThemeModeTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.selected,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = PaperColors.of(context);
    return SettingsTile(
      icon: icon,
      title: title,
      subtitle: subtitle,
      selected: selected,
      onTap: onTap,
      trailing: Icon(
        selected
            ? Symbols.radio_button_checked_rounded
            : Symbols.radio_button_unchecked_rounded,
        color: selected ? colors.primaryText : colors.textSecondary,
      ),
    );
  }
}
