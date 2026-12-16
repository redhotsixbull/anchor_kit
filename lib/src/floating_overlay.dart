import 'package:flutter/scheduler.dart';
import 'package:flutter/widgets.dart';

import 'compute_position.dart';
import 'middleware.dart';
import 'placement.dart';

/// Builds the floating element of a [FloatingOverlay].
///
/// `position` is the resolved [PositionResult] — the placement actually used
/// and whatever the middleware reported — so the content can adapt to it: point
/// an arrow the right way, cap its height to the space available.
///
/// The builder also runs once *before* positioning, offstage, so the element
/// can be measured. That call receives a provisional result: the requested
/// placement, [Offset.zero], and empty `middlewareData`. Read middleware data
/// defensively (`position.middlewareData['arrow'] as Map?`), never with `!`.
typedef FloatingBuilder = Widget Function(
  BuildContext context,
  PositionResult position,
);

/// Renders [floating] into an [Overlay] positioned relative to the child
/// widget, according to [placement] + [middleware].
///
/// The overlay is inserted while [isOpen] is true and removed otherwise. While
/// open, the anchor's global rectangle is tracked once per frame: any change —
/// ancestor scrolling, window resize/rotation, or the anchor itself moving —
/// re-positions the floating element. The floating element is also re-measured
/// each frame, so content that changes size stays correctly positioned.
///
/// Set [barrierDismissible] with an [onDismiss] callback to have a tap anywhere
/// outside the floating element request a close (useful for dropdowns / selects
/// / popovers). The barrier is fully transparent and does not block the anchor
/// from re-opening.
class FloatingOverlay extends StatefulWidget {
  /// Creates an overlay anchored to [child].
  const FloatingOverlay({
    super.key,
    required this.isOpen,
    required this.floating,
    required this.child,
    this.placement = Placement.bottom,
    this.middleware = const [],
    this.barrierDismissible = false,
    this.onDismiss,
  });

  /// Whether the floating element is currently shown.
  final bool isOpen;

  /// Builds the floating element. See [FloatingBuilder] — including the
  /// provisional measuring call.
  final FloatingBuilder floating;

  /// The anchor: the widget the floating element is positioned against. It is
  /// always built in place, whether or not the overlay is open.
  final Widget child;

  /// The preferred placement. Middleware may resolve a different one; the
  /// builder receives the one actually used.
  final Placement placement;

  /// The positioning pipeline, applied in order. Empty by default, which
  /// leaves the floating element flush against the anchor.
  final List<Middleware> middleware;

  /// If true (and [onDismiss] is provided), a transparent full-screen barrier
  /// is placed behind the floating element; tapping it calls [onDismiss].
  final bool barrierDismissible;

  /// Called when the barrier is tapped. Typically flips your `isOpen` state.
  final VoidCallback? onDismiss;

  @override
  State<FloatingOverlay> createState() => _FloatingOverlayState();
}

class _FloatingOverlayState extends State<FloatingOverlay> {
  OverlayEntry? _entry;
  final _anchorKey = GlobalKey();
  Rect? _lastAnchorRect;

  @override
  void initState() {
    super.initState();
    if (widget.isOpen) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _open());
    }
  }

  @override
  void didUpdateWidget(covariant FloatingOverlay oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.isOpen != oldWidget.isOpen) {
      _runWhenSafe(() => widget.isOpen ? _open() : _close());
    } else if (widget.isOpen) {
      _runWhenSafe(() => _entry?.markNeedsBuild());
    }
  }

  /// Runs an [Overlay]-mutating action, deferring it to just after the frame if
  /// we're currently inside build/layout. `didUpdateWidget` can fire while an
  /// ancestor is laying out (e.g. under a `LayoutBuilder`, or during a
  /// per-frame rebuild); inserting/removing/rebuilding an overlay entry then
  /// would mark the already-built [Overlay] dirty and throw
  /// "setState() called during build". Post-frame it is safe.
  void _runWhenSafe(VoidCallback action) {
    final phase = SchedulerBinding.instance.schedulerPhase;
    final building = phase == SchedulerPhase.persistentCallbacks ||
        phase == SchedulerPhase.midFrameMicrotasks;
    if (building) {
      SchedulerBinding.instance.addPostFrameCallback((_) {
        if (mounted) action();
      });
    } else {
      action();
    }
  }

  void _open() {
    if (_entry != null || !mounted) return;
    final overlay = Overlay.maybeOf(context);
    if (overlay == null) return;
    _entry = OverlayEntry(builder: _buildOverlay);
    overlay.insert(_entry!);
    _lastAnchorRect = null;
    _trackAnchor();
  }

  void _close() {
    _entry?.remove();
    _entry = null;
    _lastAnchorRect = null;
  }

  /// Re-arms itself every frame while the overlay is open, re-positioning only
  /// when the anchor's global rect actually changes (cheap: one localToGlobal
  /// per frame).
  void _trackAnchor() {
    if (_entry == null) return;
    final box = _anchorKey.currentContext?.findRenderObject() as RenderBox?;
    if (box != null && box.hasSize && box.attached) {
      final rect = box.localToGlobal(Offset.zero) & box.size;
      if (rect != _lastAnchorRect) {
        _lastAnchorRect = rect;
        _entry!.markNeedsBuild();
      }
    }
    SchedulerBinding.instance.addPostFrameCallback((_) {
      if (mounted) _trackAnchor();
    });
  }

  @override
  void dispose() {
    _close();
    super.dispose();
  }

  Widget _buildOverlay(BuildContext overlayContext) {
    final anchorBox =
        _anchorKey.currentContext?.findRenderObject() as RenderBox?;
    if (anchorBox == null || !anchorBox.hasSize) {
      return const SizedBox.shrink();
    }

    // Position in the Overlay's own coordinate space: the floating element is
    // a `Positioned` inside it, so global numbers would be off by wherever the
    // Overlay sits (a side panel, a nested Navigator). The viewport is the
    // Overlay's area — the floating element cannot be shown outside it anyway.
    // Before the Overlay has been laid out, fall back to the screen.
    final overlayBox =
        Overlay.maybeOf(context)?.context.findRenderObject() as RenderBox?;
    final Rect anchorRect;
    final Rect viewport;
    if (overlayBox != null && overlayBox.hasSize && overlayBox.attached) {
      anchorRect =
          anchorBox.localToGlobal(Offset.zero, ancestor: overlayBox) &
              anchorBox.size;
      viewport = Offset.zero & overlayBox.size;
    } else {
      anchorRect = anchorBox.localToGlobal(Offset.zero) & anchorBox.size;
      viewport = Offset.zero & MediaQuery.sizeOf(overlayContext);
    }

    final positioned = _MeasureAndPosition(
      anchor: anchorRect,
      viewport: viewport,
      placement: widget.placement,
      middleware: widget.middleware,
      builder: widget.floating,
    );

    if (!widget.barrierDismissible || widget.onDismiss == null) {
      return positioned;
    }
    return Stack(
      children: [
        Positioned.fill(
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: widget.onDismiss,
            child: const SizedBox.expand(),
          ),
        ),
        positioned,
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return KeyedSubtree(key: _anchorKey, child: widget.child);
  }
}

class _MeasureAndPosition extends StatefulWidget {
  const _MeasureAndPosition({
    required this.anchor,
    required this.viewport,
    required this.placement,
    required this.middleware,
    required this.builder,
  });

  final Rect anchor;
  final Rect viewport;
  final Placement placement;
  final List<Middleware> middleware;
  final FloatingBuilder builder;

  @override
  State<_MeasureAndPosition> createState() => _MeasureAndPositionState();
}

class _MeasureAndPositionState extends State<_MeasureAndPosition> {
  Size? _measuredSize;
  final _measureKey = GlobalKey();

  void _scheduleMeasure() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final box = _measureKey.currentContext?.findRenderObject() as RenderBox?;
      if (box == null || !box.hasSize) return;
      // Re-measure every frame so content that changes size stays positioned.
      if (_measuredSize != box.size) {
        setState(() => _measuredSize = box.size);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    _scheduleMeasure();
    final size = _measuredSize;

    if (size == null) {
      // First pass: lay the child out invisibly so we can measure it, then
      // rebuild once its size is known.
      return Positioned(
        left: 0,
        top: 0,
        child: Offstage(
          child: KeyedSubtree(
            key: _measureKey,
            child: Builder(
              builder: (ctx) => widget.builder(
                ctx,
                PositionResult(
                  offset: Offset.zero,
                  placement: widget.placement,
                  middlewareData: const {},
                ),
              ),
            ),
          ),
        ),
      );
    }

    final result = computePosition(
      anchor: widget.anchor,
      floating: size,
      viewport: widget.viewport,
      placement: widget.placement,
      middleware: widget.middleware,
    );

    return Positioned(
      left: result.offset.dx,
      top: result.offset.dy,
      child: KeyedSubtree(
        key: _measureKey,
        child: widget.builder(context, result),
      ),
    );
  }
}
