## 0.2.2

Two positioning fixes, plus housekeeping for current Flutter. No API changes.

- **Fixed: `Flip` dropped the gap from an earlier `OffsetMiddleware`.** The
  flipped position was recomputed from the bare base offset, so with the
  recommended `[OffsetMiddleware(8), Flip(), …]` a flipped element sat flush
  against its anchor instead of 8px away, and lost any cross-axis nudge. Flip
  now carries both over to the new side, as `AutoPlacement` already did.
- **Fixed: `FloatingOverlay` misplaced its element in an `Overlay` that is not
  at the screen's origin** (a side panel, a nested `Navigator`). The anchor was
  measured in screen coordinates and the result applied inside the `Overlay`,
  so the element landed off by the `Overlay`'s own offset. Positioning now
  happens in the `Overlay`'s coordinate space, and the viewport is the
  `Overlay`'s area rather than the whole screen. Overlays at the origin — the
  usual case — are unaffected.
- `FloatingBuilder` now documents the provisional result its offstage
  measuring call receives (requested placement, `Offset.zero`, empty
  `middlewareData`), and `doc/API.md` describes `Flip`'s least-overflow
  fallback and `Shift`'s `mainAxis` / `crossAxis` / `rtl` options correctly.
- **Every declared public member now has a doc comment.** `Placement` and its twelve
  constants, `PlacementSide` / `PlacementAlign`, `computePosition`,
  `PositionResult`, `Middleware` / `MiddlewareState` / `MiddlewareResult`,
  `FloatingBuilder`, every middleware constructor and option, and the library
  itself. Roughly one public element in five was documented before, which put
  the package under pub.dev's documentation threshold. The
  `public_member_api_docs` lint is now on, so an undocumented public member
  fails `flutter analyze`.
- **Tests and the example import `package:material_ui/material_ui.dart`.**
  Flutter 3.50 deprecated `package:flutter/material.dart`, which made
  `flutter analyze` fail on current stable (12 infos, all in the example and
  tests — `lib/` never imported it). `material_ui` is a **dev** dependency
  only: running the tests or the example needs Flutter 3.47 or newer, using
  the package does not, and the minimum SDK is unchanged.
- **New: `test/design_system_neutral_test.dart`** — fails the suite if anything
  under `lib/` imports Material or Cupertino (in-framework or standalone), or
  if either becomes a runtime dependency. The package has always been headless;
  now that is checked.
- **`doc/API.md` no longer names versions.** It said `Offset4` was "kept until
  v0.1.0" in one place and "scheduled for removal in 0.3.0" in another; the
  first was two releases stale. Both now point at the roadmap, `doc/SPEC.md`
  states the alias's obligation instead of a date, and
  `docs_freshness_test.dart` rejects version literals in `doc/API.md` (full,
  `v`-prefixed short, and SDK floors such as "Flutter 3.50").
- `flutter_lints` 5 → 6 (two `unnecessary_underscores` fixes in the example
  and tests).
- The example's own smoke test looked for a title the app no longer has and
  had been failing unnoticed, because CI only ran the package's tests. Fixed,
  and CI now runs the example's tests too.

## 0.2.1

Documentation hygiene — no behaviour changes.

- **`doc/API.md` caught up with 0.2.0.** `AutoPlacement`, `SizeMiddleware` and
  `Hide` shipped in 0.2.0 and were documented in the README, but the API
  reference still stopped at `Arrow` — all three now have entries with their
  constructor arguments and the `middlewareData` keys they write. The
  `Placement` section also names `PlacementSide` / `PlacementAlign`, which had
  never been mentioned by name despite being how you read a resolved placement
  (`position.placement.side`).
- **`Offset4` is documented as deprecated**, with the replacement spelled out.
  Its deprecation message said it would be removed in `v0.1.0` — a version that
  had already shipped — and now names `0.3.0`.
- **The README no longer carries version numbers.** The status line restated the
  release and Install pinned `^0.2.0`; both had to be edited every release and
  are exactly what went stale in sibling packages. `pubspec.yaml` is the
  version, `CHANGELOG.md` is the history, the pub.dev badge renders the current
  number. Install is now `flutter pub add anchor_kit`.
- **New: `test/docs_freshness_test.dart`** — fails the suite if the README
  contains a version literal, if `CHANGELOG.md`'s newest entry doesn't match
  `pubspec.yaml`, or if a public type has no entry in `doc/API.md` (this is the
  guard that found the three undocumented middleware).
- **New: `test/readme_snippets_test.dart`** — compile-checks every Dart snippet
  in the README and `doc/API.md` against the real API, including each documented
  middleware constructor and the "write your own middleware" example.

## 0.2.0

Stable release of the 0.2.0 line (the `0.2.0-dev.*` notes below are the full
history). Headline changes since `0.1.x`:

- **New middleware:** `SizeMiddleware` (available-space reporting for capped,
  scrollable menus), `AutoPlacement` (pick the side with the most room), and
  `Hide` (flag when the anchor scrolls off-screen). `Shift` gained main-axis /
  cross-axis / RTL controls.
- **Fix (`FloatingOverlay`):** overlay mutations are deferred out of the
  build/layout phase, so opening/updating an overlay under a `LayoutBuilder`
  (or rebuilt per-frame) no longer throws `setState() called during build` on
  Flutter 3.35+.
- **Fix (`AutoPlacement`):** preserves an earlier `OffsetMiddleware` gap across a
  re-place, and only keeps the current side when it is an allowed candidate.
- **Example:** a new **Stress test** recipe — an in-app performance harness with
  a live FPS / build / raster / jank readout and a `computePosition`
  micro-benchmark.
- **Docs:** README gained a measured **Performance** section; install/status
  point at `^0.2.0`.

All public API additions are backward compatible with `0.1.x`.

## 0.2.0-dev.3

- **Fix (`FloatingOverlay`):** opening/updating an overlay no longer throws
  `setState() called during build`. When a `FloatingOverlay` is rebuilt during a
  layout pass — e.g. nested under a `LayoutBuilder`, or rebuilt every frame — its
  `didUpdateWidget` used to insert/remove/rebuild the `Overlay` entry
  synchronously, marking the already-built `Overlay` dirty mid-build. Overlay
  mutations triggered during build/layout are now deferred to just after the
  frame. Surfaced on Flutter 3.35+ where `Overlay` is stricter.

## 0.2.0-dev.2

- **Fix (`AutoPlacement`):** an earlier `OffsetMiddleware` gap is now preserved
  when `AutoPlacement` resolves to a different side — the offset is re-projected
  onto the chosen side's axes instead of snapping the element back to the bare
  base position (it used to touch the anchor after a re-place).
- **Fix (`AutoPlacement`):** the "keep the current placement if it fits"
  fast-path no longer retains a side that the caller excluded from `candidates`;
  the current placement is kept only when it is actually a candidate.
- **Docs:** `README` install/status now point at `^0.2.0`.

## 0.2.0-dev.1

Prerelease of 0.2.0 — opt in with `anchor_kit: 0.2.0-dev.1`. Stable users stay
on 0.1.x until 0.2.0 ships.

- **New middleware:**
  - `SizeMiddleware` — reports available space on the resolved side
    (`data['size'] = {availableWidth, availableHeight}`) so a long menu can cap
    its height to the viewport and scroll. New "Size" example recipe.
  - `AutoPlacement` — picks the side with the most room (keeps the current side
    if it fits, else least overflow); use instead of `Flip`.
  - `Hide` — flags `data['hide'] = {referenceHidden}` when the anchor scrolls
    off-screen.
- **`Shift`** now clamps only the **main axis** by default (was both axes), so
  it no longer detaches the floating element from its anchor. Opt into
  `crossAxis: true`; `rtl: true` keeps the right edge for oversized elements.
- Note: `SizeMiddleware` collides with `dart:ui`'s `Size`, hence the
  `Middleware` suffix.

## 0.1.1

- **Docs:** denser, mobile-sized screenshots (430×820) so the README images
  read clearly instead of tall, mostly-empty frames. No code changes.

## 0.1.0

- **New:** `FloatingOverlay` gains `barrierDismissible` + `onDismiss` — a
  transparent tap-outside-to-close barrier for dropdowns / selects / popovers.
- **Example:** rebuilt into a recipe gallery — placement playground, tooltip,
  dropdown, select (flips up), and a popover-with-arrow card. Deep-linkable via
  `?demo=<id>` on web. Now runs on web too.
- **Docs:** README overhauled with screenshots, concept explanations
  (offset/flip/shift/arrow) and a "Known limitations" section.
- Bundles all `0.0.2` fixes below.

## 0.0.2

- **Fix:** `FloatingOverlay` now follows the anchor when an **ancestor**
  scrolls (previously it only listened to descendant scrolls and silently
  failed to reposition). It also repositions on window resize/rotation and
  re-measures the floating child each frame so size changes stay positioned.
- **Fix:** `Flip` no longer spuriously flips a placement that already fits but
  touches a viewport edge; and when neither side fits it keeps the side that
  overflows least instead of always the original.
- **Fix:** `Shift` keeps the start edge visible when the floating element is
  larger than the viewport (was pinned to the far edge).
- **Fix:** `Arrow` no longer throws when the floating element is too small to
  honour padding — it centres the arrow instead.
- **API:** `Offset4` renamed to `OffsetMiddleware` (old name kept as a
  deprecated alias until v0.1.0).
- Lifecycle: `mounted` guards on overlay open/measurement.
- Docs: added `docs/SPEC.md`; added `FloatingOverlay` widget tests (including
  scroll-follow) and middleware edge-case tests.

## 0.0.1

- Initial scaffold: `computePosition`, `Placement`, middleware (`Offset4`, `Flip`, `Shift`, `Arrow`), `FloatingOverlay` widget.
