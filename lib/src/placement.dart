/// The side of the anchor a floating element is placed on.
enum PlacementSide {
  /// Above the anchor.
  top,

  /// To the right of the anchor.
  right,

  /// Below the anchor.
  bottom,

  /// To the left of the anchor.
  left,
}

/// How a floating element lines up with its anchor *along* the side it is
/// placed on.
///
/// For [PlacementSide.top] and [PlacementSide.bottom] that is the horizontal
/// axis; for [PlacementSide.left] and [PlacementSide.right] the vertical one.
/// `start` is always the left (or top) edge — it does not follow the text
/// direction.
enum PlacementAlign {
  /// Leading edges flush: left edges for a top/bottom placement, top edges for
  /// a left/right one.
  start,

  /// Centred on the anchor.
  center,

  /// Trailing edges flush: right edges for a top/bottom placement, bottom
  /// edges for a left/right one.
  end,
}

/// Where a floating element sits relative to its anchor: a [side], plus an
/// alignment ([align]) along that side.
///
/// Use one of the twelve constants ([top], [bottomStart], …) or build one
/// directly. A [Placement] is a value — two with the same side and alignment
/// are equal.
class Placement {
  /// Creates a placement on [side], centred unless [align] says otherwise.
  const Placement(this.side, [this.align = PlacementAlign.center]);

  /// The side of the anchor the floating element is placed on.
  final PlacementSide side;

  /// How the floating element lines up along [side].
  final PlacementAlign align;

  /// Above the anchor, centred.
  static const top = Placement(PlacementSide.top);

  /// Above the anchor, left edges flush.
  static const topStart = Placement(PlacementSide.top, PlacementAlign.start);

  /// Above the anchor, right edges flush.
  static const topEnd = Placement(PlacementSide.top, PlacementAlign.end);

  /// To the right of the anchor, centred.
  static const right = Placement(PlacementSide.right);

  /// To the right of the anchor, top edges flush.
  static const rightStart = Placement(PlacementSide.right, PlacementAlign.start);

  /// To the right of the anchor, bottom edges flush.
  static const rightEnd = Placement(PlacementSide.right, PlacementAlign.end);

  /// Below the anchor, centred.
  static const bottom = Placement(PlacementSide.bottom);

  /// Below the anchor, left edges flush.
  static const bottomStart = Placement(PlacementSide.bottom, PlacementAlign.start);

  /// Below the anchor, right edges flush.
  static const bottomEnd = Placement(PlacementSide.bottom, PlacementAlign.end);

  /// To the left of the anchor, centred.
  static const left = Placement(PlacementSide.left);

  /// To the left of the anchor, top edges flush.
  static const leftStart = Placement(PlacementSide.left, PlacementAlign.start);

  /// To the left of the anchor, bottom edges flush.
  static const leftEnd = Placement(PlacementSide.left, PlacementAlign.end);

  /// The same alignment on the opposite side: `top` ↔ `bottom`,
  /// `left` ↔ `right`. This is what `Flip` tries when a placement overflows.
  Placement flipSide() {
    return Placement(
      switch (side) {
        PlacementSide.top => PlacementSide.bottom,
        PlacementSide.bottom => PlacementSide.top,
        PlacementSide.left => PlacementSide.right,
        PlacementSide.right => PlacementSide.left,
      },
      align,
    );
  }

  /// Whether the floating element sits above or below the anchor.
  bool get isVertical => side == PlacementSide.top || side == PlacementSide.bottom;

  /// Whether the floating element sits to the left or right of the anchor.
  bool get isHorizontal => !isVertical;

  @override
  String toString() => 'Placement($side, $align)';

  @override
  bool operator ==(Object other) =>
      other is Placement && other.side == side && other.align == align;

  @override
  int get hashCode => Object.hash(side, align);
}
