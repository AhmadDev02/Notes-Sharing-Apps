import 'package:material_symbols_icons/symbols.dart';
import 'package:material_ui/material_ui.dart';
import 'package:noteapps_ahmaddev02/ui/core/theme/paper_colors.dart';
import 'package:noteapps_ahmaddev02/ui/core/theme/paper_typography.dart';

/// Minimalist top app bar for secondary pages (Editor, Detail, Search).
class CustomAppBar extends StatelessWidget implements PreferredSizeWidget {
  const CustomAppBar({
    super.key,
    this.title,
    this.titleWidget,
    this.leading,
    this.actions = const <Widget>[],
    this.backgroundColor,
    this.onBack,
  });

  final String? title;
  final Widget? titleWidget;
  final Widget? leading;
  final List<Widget> actions;
  final Color? backgroundColor;
  final VoidCallback? onBack;

  @override
  Size get preferredSize => const Size.fromHeight(60);

  @override
  Widget build(BuildContext context) {
    final colors = PaperColors.of(context);
    return AppBar(
      backgroundColor: backgroundColor ?? colors.background,
      elevation: 0,
      scrolledUnderElevation: 0,
      centerTitle: false,
      leadingWidth: 56,
      leading: leading ??
          (Navigator.of(context).canPop()
              ? IconButton(
                  tooltip: 'Back',
                  onPressed: onBack ?? () => Navigator.of(context).maybePop(),
                  icon: Icon(
                    Symbols.arrow_back_rounded,
                    color: colors.textPrimary,
                  ),
                )
              : null),
      title: titleWidget ??
          (title != null
              ? Text(
                  title!,
                  style: PaperTypography.sectionHeading(colors.textPrimary),
                )
              : null),
      actions: <Widget>[
        ...actions,
        const SizedBox(width: 6),
      ],
    );
  }
}
