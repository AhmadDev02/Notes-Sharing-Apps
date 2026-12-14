import 'dart:math' as math;

import 'package:flutter/services.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:material_ui/material_ui.dart';
import 'package:noteapps_ahmaddev02/domain/models/note_model.dart';
import 'package:noteapps_ahmaddev02/ui/core/theme/paper_colors.dart';
import 'package:noteapps_ahmaddev02/ui/core/theme/paper_typography.dart';
import 'package:noteapps_ahmaddev02/ui/core/widgets/note_category_label.dart';
import 'package:noteapps_ahmaddev02/ui/core/widgets/paper_fold/paper_fold_controller.dart';
import 'package:noteapps_ahmaddev02/ui/core/widgets/paper_fold/paper_fold_painter.dart';

/// Signature Note Card rendered as a physical paper sheet with an interactive
/// diagonal folded corner at the bottom-right.
class FoldedPaperCard extends StatefulWidget {
  const FoldedPaperCard({
    super.key,
    required this.note,
    required this.onTap,
    this.onLongPress,
    this.onToggleFavorite,
    this.onTogglePin,
    this.compact = false,
  });

  final NoteModel note;
  final VoidCallback onTap;
  final VoidCallback? onLongPress;
  final VoidCallback? onToggleFavorite;
  final VoidCallback? onTogglePin;
  final bool compact;

  @override
  State<FoldedPaperCard> createState() => _FoldedPaperCardState();
}

class _FoldedPaperCardState extends State<FoldedPaperCard>
    with SingleTickerProviderStateMixin {
  late final PaperFoldController _foldController;
  bool _isFocused = false;
  bool _isHovered = false;

  @override
  void initState() {
    super.initState();
    _foldController = PaperFoldController(vsync: this);
  }

  @override
  void dispose() {
    _foldController.dispose();
    super.dispose();
  }

  bool get _reduceMotion =>
      MediaQuery.maybeDisableAnimationsOf(context) ?? false;

  void _handleCornerDragUpdate(DragUpdateDetails details) {
    final delta = (-details.delta.dx - details.delta.dy) / 56.0;
    _foldController.setDragProgress(_foldController.value + delta);
  }

  void _handleCornerDragEnd(DragEndDetails details) {
    _foldController.release(disableAnimation: _reduceMotion);
  }

  void _handleCardTap() {
    _foldController.peek(disableAnimation: _reduceMotion);
    widget.onTap();
  }

  @override
  Widget build(BuildContext context) {
    final colors = PaperColors.of(context);
    final brightness = Theme.of(context).brightness;
    final sheetColor = colors.paperColorForId(widget.note.colorId);
    final foldColor = colors.foldColorForSurface(sheetColor, brightness);
    final foldBackColor =
        colors.foldBackColorForSurface(sheetColor, brightness);

    final titleText = widget.note.title.trim().isEmpty
        ? 'Untitled note'
        : widget.note.title.trim();
    final previewText = widget.note.content.trim().isEmpty
        ? 'Empty note sheet'
        : widget.note.content.trim();
    final updatedLabel = NoteModel.formatDisplayDate(widget.note.updatedDate);

    return RepaintBoundary(
      child: FocusableActionDetector(
        onShowFocusHighlight: (focused) {
          if (_isFocused != focused) {
            setState(() => _isFocused = focused);
          }
        },
        onShowHoverHighlight: (hovered) {
          if (_isHovered != hovered) {
            setState(() => _isHovered = hovered);
          }
          if (hovered) {
            _foldController.fold(disableAnimation: _reduceMotion);
          } else {
            _foldController.release(disableAnimation: _reduceMotion);
          }
        },
        shortcuts: const <ShortcutActivator, Intent>{
          SingleActivator(LogicalKeyboardKey.enter): ActivateIntent(),
          SingleActivator(LogicalKeyboardKey.space): ActivateIntent(),
        },
        actions: <Type, Action<Intent>>{
          ActivateIntent: CallbackAction<ActivateIntent>(
            onInvoke: (_) {
              _handleCardTap();
              return null;
            },
          ),
        },
        mouseCursor: SystemMouseCursors.click,
        child: Semantics(
          button: true,
          label: 'Note $titleText, category ${widget.note.category}',
          child: AnimatedBuilder(
            animation: _foldController,
            builder: (context, child) {
              return CustomPaint(
                painter: PaperFoldPainter(
                  foldProgress: _foldController.value,
                  surfaceColor: sheetColor,
                  foldColor: foldColor,
                  foldBackColor: foldBackColor,
                  borderColor: colors.border,
                  shadowColor: colors.paperShadow,
                  brightness: brightness,
                  isFocused: _isFocused,
                  focusColor: colors.primaryAction,
                ),
                child: child,
              );
            },
            child: Stack(
              children: <Widget>[
                GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: _handleCardTap,
                  onLongPress: widget.onLongPress,
                  onTapDown: (_) {
                    _foldController.fold(disableAnimation: _reduceMotion);
                  },
                  onTapCancel: () {
                    _foldController.release(disableAnimation: _reduceMotion);
                  },
                  onTapUp: (_) {
                    _foldController.release(disableAnimation: _reduceMotion);
                  },
                  child: Padding(
                    padding: EdgeInsets.fromLTRB(
                      15,
                      13,
                      15,
                      widget.compact ? 16 : 18,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: <Widget>[
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: <Widget>[
                            Flexible(
                              child: NoteCategoryLabel(
                                label: widget.note.category,
                              ),
                            ),
                            const Spacer(),
                            if (widget.note.isPinned)
                              _CardIndicatorIcon(
                                icon: Symbols.keep_rounded,
                                color: colors.primaryText,
                                tooltip: 'Pinned note',
                                isPin: true,
                                onTap: widget.onTogglePin,
                              ),
                            if (widget.note.isFavorite)
                              _CardIndicatorIcon(
                                icon: Symbols.star_rounded,
                                color: colors.starGold,
                                tooltip: 'Favorite note',
                                onTap: widget.onToggleFavorite,
                              ),
                          ],
                        ),
                        const SizedBox(height: 10),
                        Text(
                          titleText,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: PaperTypography.noteTitle(colors.textPrimary),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          previewText,
                          maxLines: widget.compact ? 2 : 3,
                          overflow: TextOverflow.ellipsis,
                          style: PaperTypography.body(colors.textSecondary)
                              .copyWith(fontSize: 13.5, height: 1.42),
                        ),
                        const SizedBox(height: 14),
                        Padding(
                          padding: const EdgeInsets.only(right: 22),
                          child: Row(
                            children: <Widget>[
                              Icon(
                                Symbols.calendar_today_rounded,
                                size: 12,
                                color: colors.textSecondary,
                              ),
                              const SizedBox(width: 5),
                              Expanded(
                                child: Text(
                                  updatedLabel,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: PaperTypography.metadata(
                                    colors.textSecondary,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                // Dedicated interactive corner handle for dragging or peeking the fold.
                Positioned(
                  right: 0,
                  bottom: 0,
                  width: 48,
                  height: 48,
                  child: Semantics(
                    label: 'Lift paper corner',
                    button: true,
                    child: GestureDetector(
                      behavior: HitTestBehavior.translucent,
                      onTap: () => _foldController.peek(
                        disableAnimation: _reduceMotion,
                      ),
                      onPanUpdate: _handleCornerDragUpdate,
                      onPanEnd: _handleCornerDragEnd,
                      onPanCancel: () => _foldController.release(
                        disableAnimation: _reduceMotion,
                      ),
                      child: const SizedBox(width: 48, height: 48),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _CardIndicatorIcon extends StatelessWidget {
  const _CardIndicatorIcon({
    required this.icon,
    required this.color,
    required this.tooltip,
    this.isPin = false,
    this.onTap,
  });

  final IconData icon;
  final Color color;
  final String tooltip;
  final bool isPin;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final child = Transform.rotate(
      angle: isPin ? math.pi / 12 : 0,
      child: Icon(icon, size: 19, fill: 1.0, color: color),
    );

    if (onTap == null) {
      return Padding(
        padding: const EdgeInsets.only(left: 4),
        child: Tooltip(
          message: tooltip,
          child: child,
        ),
      );
    }

    return Tooltip(
      message: tooltip,
      child: InkResponse(
        onTap: onTap,
        radius: 18,
        child: ConstrainedBox(
          constraints: const BoxConstraints(
            minWidth: 28,
            minHeight: 28,
          ),
          child: Center(child: child),
        ),
      ),
    );
  }
}
