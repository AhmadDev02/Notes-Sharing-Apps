import 'package:material_symbols_icons/symbols.dart';
import 'package:material_ui/material_ui.dart';
import 'package:noteapps_ahmaddev02/ui/core/theme/paper_colors.dart';
import 'package:noteapps_ahmaddev02/ui/core/theme/paper_typography.dart';

/// Soft rounded paper search bar supporting live input, clear action,
/// and an optional filter/search shortcut button.
class SearchBarWidget extends StatelessWidget {
  const SearchBarWidget({
    super.key,
    required this.controller,
    required this.onChanged,
    this.hintText = 'Search notes...',
    this.onClear,
    this.onSubmitted,
    this.onFilterTap,
    this.autofocus = false,
    this.focusNode,
  });

  final TextEditingController controller;
  final ValueChanged<String> onChanged;
  final String hintText;
  final VoidCallback? onClear;
  final ValueChanged<String>? onSubmitted;
  final VoidCallback? onFilterTap;
  final bool autofocus;
  final FocusNode? focusNode;

  @override
  Widget build(BuildContext context) {
    final colors = PaperColors.of(context);

    return ValueListenableBuilder<TextEditingValue>(
      valueListenable: controller,
      builder: (context, value, _) {
        final hasText = value.text.isNotEmpty;
        return Container(
          decoration: BoxDecoration(
            color: colors.paperSurface,
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: colors.border),
            boxShadow: <BoxShadow>[
              BoxShadow(
                color: colors.paperShadow,
                blurRadius: 12,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: TextField(
            controller: controller,
            focusNode: focusNode,
            autofocus: autofocus,
            onChanged: onChanged,
            onSubmitted: onSubmitted,
            textInputAction: TextInputAction.search,
            style: PaperTypography.body(colors.textPrimary),
            decoration: InputDecoration(
              hintText: hintText,
              hintStyle: PaperTypography.body(colors.textSecondary),
              filled: false,
              border: InputBorder.none,
              enabledBorder: InputBorder.none,
              focusedBorder: InputBorder.none,
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 16,
                vertical: 14,
              ),
              prefixIcon: Icon(
                Symbols.search_rounded,
                color: colors.textSecondary,
                size: 22,
              ),
              suffixIcon: Row(
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  if (hasText)
                    IconButton(
                      tooltip: 'Clear search',
                      onPressed: () {
                        controller.clear();
                        onChanged('');
                        onClear?.call();
                      },
                      icon: Icon(
                        Symbols.close_rounded,
                        color: colors.textSecondary,
                        size: 20,
                      ),
                    ),
                  if (onFilterTap != null)
                    IconButton(
                      tooltip: 'Open search and filters',
                      onPressed: onFilterTap,
                      icon: Icon(
                        Symbols.tune_rounded,
                        color: colors.primaryText,
                        size: 20,
                      ),
                    ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
