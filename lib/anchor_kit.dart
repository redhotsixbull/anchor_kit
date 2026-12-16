/// Headless anchor positioning for popovers, tooltips, dropdowns and menus.
///
/// Two layers, usable separately:
///
///  * [computePosition] — pure geometry. Give it an anchor rect, a floating
///    size, a viewport and a [Placement]; get back where the floating element
///    goes. A list of [Middleware] ([OffsetMiddleware], [Flip], [Shift],
///    [Arrow], [SizeMiddleware], [AutoPlacement], [Hide]) adjusts the result
///    in order.
///  * [FloatingOverlay] — the widget that measures an anchor, runs
///    [computePosition] and renders your floating content in an `Overlay`,
///    tracking the anchor as it scrolls or resizes.
///
/// Nothing here draws anything of its own or depends on a design system: what
/// the floating element looks like is entirely up to the builder you pass.
library;

export 'src/placement.dart';
export 'src/compute_position.dart';
export 'src/middleware.dart';
export 'src/middleware/offset.dart';
export 'src/middleware/flip.dart';
export 'src/middleware/shift.dart';
export 'src/middleware/arrow.dart';
export 'src/middleware/size.dart';
export 'src/middleware/autoplacement.dart';
export 'src/middleware/hide.dart';
export 'src/floating_overlay.dart';
