import 'dart:ui';

import 'placement.dart';

/// Returns the floating element's *base* top-left — flush against the anchor,
/// before any middleware — for a given [Placement].
///
/// Handed to middleware as [MiddlewareState.recompute], so one that changes
/// the placement (a flip) can ask where the element would start out there.
typedef RecomputeBase = Offset Function(Placement placement);

/// Everything a [Middleware] is given: the geometry being positioned, and the
/// position left by the middleware that ran before it.
///
/// [anchor], [viewport] and [offset] are all in one coordinate space — the one
/// the caller of `computePosition` used (`FloatingOverlay` uses global
/// coordinates).
class MiddlewareState {
  /// Creates the state handed to a middleware. `computePosition` does this for
  /// each middleware in turn.
  const MiddlewareState({
    required this.anchor,
    required this.floating,
    required this.viewport,
    required this.placement,
    required this.offset,
    required this.data,
    required this.recompute,
  });

  /// The rect of the element being pointed at.
  final Rect anchor;

  /// The size of the floating element.
  final Size floating;

  /// The area the floating element is meant to stay inside.
  final Rect viewport;

  /// The placement as resolved so far: the requested one, unless an earlier
  /// middleware changed it.
  final Placement placement;

  /// The floating element's top-left as computed so far.
  final Offset offset;

  /// What the middleware earlier in the list reported, under the keys they
  /// chose (for instance `data['arrow']`). To add to it, return entries in
  /// [MiddlewareResult.data]; they are merged in for the middleware that
  /// follow.
  final Map<String, Object?> data;

  /// Returns the base (pre-middleware) top-left the floating element would
  /// have at another placement.
  final RecomputeBase recompute;
}

/// What a [Middleware] hands back: the position and placement after it has
/// run, plus anything it wants to report.
class MiddlewareResult {
  /// Creates a result. Pass `state.offset` / `state.placement` straight
  /// through for whichever of the two the middleware does not change.
  const MiddlewareResult({
    required this.offset,
    required this.placement,
    this.data,
  });

  /// The floating element's top-left after this middleware.
  final Offset offset;

  /// The placement after this middleware.
  final Placement placement;

  /// Entries to merge into the shared middleware data — visible to later
  /// middleware as [MiddlewareState.data] and to the caller as
  /// `PositionResult.middlewareData`. Null when there is nothing to report.
  final Map<String, Object?>? data;
}

/// One step of the positioning pipeline.
///
/// `computePosition` runs its middleware in list order. Each receives the
/// position and placement left by the one before it and returns its own, so
/// order matters — the usual sequence is offset, then flip, then shift, then
/// arrow. Extend this class to add a rule of your own.
abstract class Middleware {
  /// A short identifier for this middleware, such as `'flip'`.
  String get name;

  /// Returns the position and placement after this middleware has had its say.
  MiddlewareResult apply(MiddlewareState state);
}
