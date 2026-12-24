import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/physics.dart';

/// A sheet over the whole page below the status bar. It follows the finger
/// when it is pulled down, at its header or, with a [CoolSheetScrollController],
/// at the top of what scrolls in it. Opening, closing and springing back are
/// the same spring, which goes on with the speed of the finger.
class CoolSheetRoute extends PopupRoute<void> {
  CoolSheetRoute({required this.color, required this.builder});

  final Color color;
  final WidgetBuilder builder;

  /// Let go below this part of its height, the sheet closes.
  static const _closeBelow = 0.75;

  /// Let go faster than this, in pixels a second, it goes where it was thrown.
  static const _flingSpeed = 700.0;

  static final _spring = SpringDescription.withDampingRatio(
    mass: 1,
    stiffness: 380,
    ratio: 1,
  );

  final _sheet = GlobalKey();

  /// In sheet heights a second, positive upwards.
  double _velocity = 0;

  double get _height => _sheet.currentContext!.size!.height;

  /// Whether the sheet is pulled down from its place.
  bool get isPulled => controller!.value < 1;

  /// Moves the sheet by [delta] pixels, positive downwards.
  void pull(double delta) => controller!.value -= delta / _height;

  /// The finger is off, at [speed] pixels a second, positive downwards.
  void release(double speed) {
    if (!isActive) return;
    _velocity = -speed / _height;
    final close = speed.abs() > _flingSpeed
        ? speed > 0
        : controller!.value < _closeBelow;
    if (close) {
      navigator!.pop();
    } else {
      controller!.animateWith(createSimulation(forward: true));
    }
  }

  @override
  Simulation createSimulation({required bool forward}) {
    final velocity = _velocity;
    _velocity = 0;
    return SpringSimulation(
      _spring,
      controller!.value,
      forward ? 1 : 0,
      velocity,
      snapToEnd: true,
    );
  }

  @override
  Duration get transitionDuration => const Duration(milliseconds: 300);

  @override
  Color get barrierColor => Colors.black54;

  @override
  bool get barrierDismissible => true;

  @override
  String get barrierLabel => 'Close';

  /// The barrier fades with the sheet, also under the finger.
  @override
  Curve get barrierCurve => Curves.linear;

  @override
  Widget buildPage(
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
  ) => SafeArea(
    bottom: false,
    child: Align(
      alignment: Alignment.bottomCenter,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 640),
        child: SlideTransition(
          position: animation.drive(
            Tween(begin: const Offset(0, 1), end: Offset.zero),
          ),
          child: GestureDetector(
            key: _sheet,
            onVerticalDragUpdate: (details) => pull(details.primaryDelta!),
            onVerticalDragEnd: (details) => release(details.primaryVelocity!),
            child: Semantics(
              scopesRoute: true,
              explicitChildNodes: true,
              child: Material(
                color: color,
                clipBehavior: Clip.antiAlias,
                borderRadius: const BorderRadius.vertical(
                  top: Radius.circular(12),
                ),
                child: SizedBox.expand(
                  child: SafeArea(top: false, child: Builder(builder: builder)),
                ),
              ),
            ),
          ),
        ),
      ),
    ),
  );
}

/// For what scrolls in a [CoolSheetRoute]: a drag that begins at the top and
/// goes down pulls the sheet instead.
class CoolSheetScrollController extends ScrollController {
  CoolSheetScrollController(this.sheet);

  final CoolSheetRoute sheet;

  /// The finger holds the sheet.
  bool get isPulling => (position as _SheetScrollPosition)._pulling;

  @override
  ScrollPosition createScrollPosition(
    ScrollPhysics physics,
    ScrollContext context,
    ScrollPosition? oldPosition,
  ) => _SheetScrollPosition(
    sheet: sheet,
    physics: physics,
    context: context,
    oldPosition: oldPosition,
  );
}

class _SheetScrollPosition extends ScrollPositionWithSingleContext {
  _SheetScrollPosition({
    required this.sheet,
    required super.physics,
    required super.context,
    super.oldPosition,
  });

  final CoolSheetRoute sheet;

  /// Only then: who scrolls up through a long log must not close it.
  bool _beganAtTop = false;
  bool _pulling = false;

  @override
  Drag drag(DragStartDetails details, VoidCallback dragCancelCallback) {
    _beganAtTop = pixels <= minScrollExtent;
    return super.drag(details, dragCancelCallback);
  }

  @override
  void applyUserOffset(double delta) {
    if (_pulling || (_beganAtTop && delta > 0 && pixels <= minScrollExtent)) {
      sheet.pull(delta);
      _pulling = sheet.isPulled;
      return;
    }
    super.applyUserOffset(delta);
  }

  @override
  void goBallistic(double velocity) {
    if (!_pulling) return super.goBallistic(velocity);
    _pulling = false;
    super.goBallistic(0);
    sheet.release(-velocity);
  }
}
