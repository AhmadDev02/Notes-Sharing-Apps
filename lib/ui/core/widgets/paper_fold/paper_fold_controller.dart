import 'package:material_ui/material_ui.dart';

/// Controls the fold lift progress (0.0 resting corner -> 1.0 lifted corner)
/// for a [FoldedPaperCard].
class PaperFoldController extends ChangeNotifier {
  PaperFoldController({
    required TickerProvider vsync,
    Duration foldDuration = const Duration(milliseconds: 320),
    Duration releaseDuration = const Duration(milliseconds: 380),
  }) : _controller = AnimationController(
          vsync: vsync,
          duration: foldDuration,
          reverseDuration: releaseDuration,
        ) {
    _curved = CurvedAnimation(
      parent: _controller,
      curve: Curves.easeOutCubic,
      reverseCurve: Curves.easeInOutCubic,
    );
    _curved.addListener(notifyListeners);
  }

  final AnimationController _controller;
  late final CurvedAnimation _curved;

  double get value => _curved.value;
  bool get isAnimating => _controller.isAnimating;

  /// Lifts the folded corner smoothly.
  Future<void> fold({bool disableAnimation = false}) {
    if (disableAnimation) {
      _controller.value = 1.0;
      return Future<void>.value();
    }
    return _controller.forward();
  }

  /// Returns the folded corner smoothly back to its resting state.
  Future<void> release({bool disableAnimation = false}) {
    if (disableAnimation) {
      _controller.value = 0.0;
      return Future<void>.value();
    }
    return _controller.reverse();
  }

  /// Tracks direct pointer drag progress (`0.0` to `1.0`) along the corner diagonal.
  void setDragProgress(double progress) {
    _controller.value = progress.clamp(0.0, 1.0);
  }

  /// Briefly lifts and releases the corner for tactile feedback.
  Future<void> peek({bool disableAnimation = false}) async {
    if (disableAnimation) return;
    await _controller.forward();
    if (!_disposed) {
      await _controller.reverse();
    }
  }

  bool _disposed = false;

  @override
  void dispose() {
    _disposed = true;
    _curved.removeListener(notifyListeners);
    _curved.dispose();
    _controller.dispose();
    super.dispose();
  }
}
