import 'dart:ui' as ui;

import 'package:material_ui/material_ui.dart';
import 'package:noteapps_ahmaddev02/ui/core/theme/paper_colors.dart';
import 'package:noteapps_ahmaddev02/ui/core/theme/paper_typography.dart';

/// Destination metadata for [CustomBottomNavigation].
class NavDestinationItem {
  const NavDestinationItem({
    required this.label,
    required this.icon,
    required this.activeIcon,
  });

  final String label;
  final IconData icon;
  final IconData activeIcon;
}

/// Floating iOS-style frosted glass bottom navigation pill with a draggable
/// sliding selection capsule synchronized with [pageController].
class CustomBottomNavigation extends StatefulWidget {
  const CustomBottomNavigation({
    super.key,
    required this.currentIndex,
    required this.onTap,
    required this.items,
    this.pageController,
    this.onDragFractionChanged,
    this.onDragEnd,
  });

  final int currentIndex;
  final ValueChanged<int> onTap;
  final List<NavDestinationItem> items;
  final PageController? pageController;
  final ValueChanged<double>? onDragFractionChanged;
  final ValueChanged<int>? onDragEnd;

  @override
  State<CustomBottomNavigation> createState() => _CustomBottomNavigationState();
}

class _CustomBottomNavigationState extends State<CustomBottomNavigation> {
  final ValueNotifier<int> _fallbackListenable = ValueNotifier<int>(0);
  double? _dragPage;
  bool _isDragging = false;

  @override
  void dispose() {
    _fallbackListenable.dispose();
    super.dispose();
  }

  double _currentPageFraction() {
    if (_dragPage != null) return _dragPage!;
    final controller = widget.pageController;
    if (controller != null &&
        controller.hasClients &&
        controller.position.haveDimensions) {
      return controller.page ?? widget.currentIndex.toDouble();
    }
    return widget.currentIndex.toDouble();
  }

  double _fractionFromLocalX(double dx, double totalWidth) {
    if (totalWidth <= 0 || widget.items.length <= 1) return 0;
    final slotWidth = totalWidth / widget.items.length;
    final raw = (dx - slotWidth * 0.5) / (totalWidth - slotWidth);
    return raw.clamp(0.0, 1.0) * (widget.items.length - 1);
  }

  void _handleDragStart(DragStartDetails details, double barWidth) {
    final page = _fractionFromLocalX(details.localPosition.dx, barWidth);
    setState(() {
      _isDragging = true;
      _dragPage = page;
    });
    widget.onDragFractionChanged?.call(page);
  }

  void _handleDragUpdate(DragUpdateDetails details, double barWidth) {
    final page = _fractionFromLocalX(details.localPosition.dx, barWidth);
    setState(() {
      _dragPage = page;
    });
    widget.onDragFractionChanged?.call(page);
  }

  void _handleDragEnd(DragEndDetails details) {
    final target = (_dragPage ?? widget.currentIndex.toDouble())
        .round()
        .clamp(0, widget.items.length - 1);
    setState(() {
      _isDragging = false;
      _dragPage = null;
    });
    if (widget.onDragEnd != null) {
      widget.onDragEnd!(target);
    } else {
      widget.onTap(target);
    }
  }

  void _handleDragCancel() {
    setState(() {
      _isDragging = false;
      _dragPage = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    final colors = PaperColors.of(context);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bottomInset = MediaQuery.paddingOf(context).bottom;
    final reduceMotion = MediaQuery.maybeDisableAnimationsOf(context) ?? false;

    final glassFillTop = isDark
        ? const Color(0xCC272736)
        : colors.paperSurface.withValues(alpha: 0.78);
    final glassFillBottom = isDark
        ? const Color(0xD91A1A25)
        : colors.paperSecondary.withValues(alpha: 0.72);
    final outerBorder = isDark
        ? Colors.white.withValues(alpha: 0.14)
        : colors.border.withValues(alpha: 0.95);
    final pillFill = isDark
        ? Colors.white.withValues(alpha: 0.16)
        : colors.primarySoft.withValues(alpha: 0.92);
    final pillBorder = isDark
        ? Colors.white.withValues(alpha: 0.18)
        : colors.primary.withValues(alpha: 0.28);

    final Listenable listenable = widget.pageController ?? _fallbackListenable;

    return SafeArea(
      top: false,
      child: Padding(
        padding: EdgeInsets.fromLTRB(
          20,
          0,
          20,
          bottomInset > 0 ? 6 : 14,
        ),
        child: Center(
          heightFactor: 1,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 420),
            child: LayoutBuilder(
              builder: (context, constraints) {
                const innerPadding = 6.0;
                final barWidth = constraints.maxWidth;
                final trackWidth = barWidth - (innerPadding * 2);
                final slotWidth = trackWidth / widget.items.length;

                return GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onHorizontalDragStart: (d) => _handleDragStart(d, barWidth),
                  onHorizontalDragUpdate: (d) =>
                      _handleDragUpdate(d, barWidth),
                  onHorizontalDragEnd: _handleDragEnd,
                  onHorizontalDragCancel: _handleDragCancel,
                  child: Container(
                    height: 64,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(34),
                      boxShadow: <BoxShadow>[
                        BoxShadow(
                          color: colors.paperShadow.withValues(
                            alpha: isDark ? 0.55 : 0.16,
                          ),
                          blurRadius: 24,
                          offset: const Offset(0, 10),
                        ),
                      ],
                    ),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(34),
                      child: BackdropFilter(
                        filter: ui.ImageFilter.blur(
                          sigmaX: reduceMotion ? 10 : 22,
                          sigmaY: reduceMotion ? 10 : 22,
                        ),
                        child: Container(
                          padding: const EdgeInsets.all(innerPadding),
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(34),
                            border: Border.all(color: outerBorder, width: 1.1),
                            gradient: LinearGradient(
                              begin: Alignment.topCenter,
                              end: Alignment.bottomCenter,
                              colors: <Color>[glassFillTop, glassFillBottom],
                            ),
                          ),
                          child: AnimatedBuilder(
                            animation: listenable,
                            builder: (context, _) {
                              final pageFraction = _currentPageFraction().clamp(
                                0.0,
                                (widget.items.length - 1).toDouble(),
                              );
                              final activeIndex = pageFraction.round();

                              return Stack(
                                children: <Widget>[
                                  // Sliding liquid-glass pill indicator.
                                  Positioned(
                                    left: pageFraction * slotWidth,
                                    top: 0,
                                    bottom: 0,
                                    width: slotWidth,
                                    child: AnimatedScale(
                                      scale: (_isDragging && !reduceMotion)
                                          ? 1.05
                                          : 1.0,
                                      duration:
                                          const Duration(milliseconds: 140),
                                      curve: Curves.easeOutCubic,
                                      child: Container(
                                        decoration: BoxDecoration(
                                          color: pillFill,
                                          borderRadius:
                                              BorderRadius.circular(28),
                                          border: Border.all(
                                            color: pillBorder,
                                            width: 1.0,
                                          ),
                                          boxShadow: <BoxShadow>[
                                            BoxShadow(
                                              color: colors.paperShadow
                                                  .withValues(
                                                alpha: isDark ? 0.25 : 0.08,
                                              ),
                                              blurRadius: 8,
                                              offset: const Offset(0, 2),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ),
                                  ),
                                  // Interactive destination items.
                                  Row(
                                    children: List<Widget>.generate(
                                      widget.items.length,
                                      (index) {
                                        final item = widget.items[index];
                                        final isSelected = index == activeIndex;
                                        final activeColor = isDark
                                            ? Colors.white
                                            : colors.primaryText;
                                        final inactiveColor = isDark
                                            ? Colors.white
                                                .withValues(alpha: 0.72)
                                            : colors.textSecondary;

                                        return Expanded(
                                          child: Semantics(
                                            button: true,
                                            selected: isSelected,
                                            label: item.label,
                                            child: Material(
                                              color: Colors.transparent,
                                              child: InkWell(
                                                onTap: () => widget.onTap(index),
                                                borderRadius:
                                                    BorderRadius.circular(28),
                                                child: Center(
                                                  child: FittedBox(
                                                    fit: BoxFit.scaleDown,
                                                    child: Padding(
                                                      padding: const EdgeInsets
                                                          .symmetric(
                                                        horizontal: 8,
                                                        vertical: 4,
                                                      ),
                                                      child: Column(
                                                        mainAxisSize:
                                                            MainAxisSize.min,
                                                        children: <Widget>[
                                                          Icon(
                                                            isSelected
                                                                ? item
                                                                    .activeIcon
                                                                : item.icon,
                                                            size: 22,
                                                            fill: isSelected
                                                                ? 1.0
                                                                : 0.0,
                                                            color: isSelected
                                                                ? activeColor
                                                                : inactiveColor,
                                                          ),
                                                          const SizedBox(
                                                            height: 2,
                                                          ),
                                                          Text(
                                                            item.label,
                                                            maxLines: 1,
                                                            style:
                                                                PaperTypography
                                                                    .metadata(
                                                              isSelected
                                                                  ? activeColor
                                                                  : inactiveColor,
                                                            ).copyWith(
                                                              fontSize: 11,
                                                              fontWeight:
                                                                  isSelected
                                                                      ? FontWeight
                                                                          .w700
                                                                      : FontWeight
                                                                          .w500,
                                                            ),
                                                          ),
                                                        ],
                                                      ),
                                                    ),
                                                  ),
                                                ),
                                              ),
                                            ),
                                          ),
                                        );
                                      },
                                    ),
                                  ),
                                ],
                              );
                            },
                          ),
                        ),
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}
