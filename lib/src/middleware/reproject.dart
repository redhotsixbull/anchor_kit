import 'dart:ui';

import '../placement.dart';

/// Re-expresses [delta] — what earlier middleware (typically
/// `OffsetMiddleware`) added on top of the base offset for side [from] — in
/// terms of side [to], so a gap away from the anchor stays a gap away from the
/// anchor after a middleware changes sides.
///
/// Uses `OffsetMiddleware`'s axis convention: the main axis is distance away
/// from the anchor; the cross axis is +x for top/bottom and +y for left/right.
///
/// Internal to the package (not exported): shared by the middleware that
/// change sides, `Flip` and `AutoPlacement`.
Offset reprojectDelta(Offset delta, PlacementSide from, PlacementSide to) {
  if (from == to || delta == Offset.zero) return delta;
  final (main, cross) = switch (from) {
    PlacementSide.top => (-delta.dy, delta.dx),
    PlacementSide.bottom => (delta.dy, delta.dx),
    PlacementSide.left => (-delta.dx, delta.dy),
    PlacementSide.right => (delta.dx, delta.dy),
  };
  return switch (to) {
    PlacementSide.top => Offset(cross, -main),
    PlacementSide.bottom => Offset(cross, main),
    PlacementSide.left => Offset(-main, cross),
    PlacementSide.right => Offset(main, cross),
  };
}
