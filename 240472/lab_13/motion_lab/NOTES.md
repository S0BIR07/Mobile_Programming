## Part 1 Lab Notes
1. **First question in Flutter's animation decision tree:** "Is your animation more like a drawing (exportable from a tool like Rive/Lottie) or code-driven / widget-based?" (and for code-driven: "Does it repeat forever, involve multiple coordinated widgets, or depend on custom controller lifecycle?").
2. **Three rows in T2 that use a controller under the hood:** **1. Tween** (`TweenAnimationBuilder`), **4. Implicit** (`ImplicitlyAnimatedWidget` / `AnimatedContainer`), and **8. Shared element** (`Hero` uses the route's transition `AnimationController`).
3. **Built-in animation slowed by `timeDilation = 5.0`:** The `MaterialPageRoute` page slide/fade transition and the `ListTile` ink ripple.

## Part 2 Lab Notes
1. **Tapping FAB twice quickly in `ImplicitDemo`:** It smoothly turns around from its current intermediate size/color without jumping or restarting, proving implicit widgets start from their **current in-flight value**.
2. **When `begin: 0.5` is used vs. ignored in `TweenAnimationBuilder`:** `begin` is used **only on the very first build** when the widget mounts; on every subsequent `setState` rebuild, it animates from its current value and ignores `begin`.
3. **Curve that overshoots (`Curves.easeOutBack` / `Curves.elasticOut`):** Both `elasticOut` (in T6) and `easeOutBack` (in T4) overshoot past `1.0` and settle back. Yes, it is still a `Tween` between `0` and `1`—the `Curve` simply outputs `t > 1.0` before settling at `1.0`.
4. **Removing `ValueKey(_count)` from `AnimatedSwitcher`:** Without a changing `Key`, `AnimatedSwitcher` thinks the `Text` widget is the same element and updates the string abruptly with no fade/scale transition.

## Part 3 Lab Notes
1. **Commenting out `_controller.dispose()` while repeating:** Navigating back throws `FlutterError: _ExplicitDemoState#... was disposed with an active Ticker` at `super.dispose()`.
2. **`damping: 30` vs `damping: 12` & critical damping:** `damping: 30` removes the bounce/oscillation and settles heavily. Critical damping is $2 \times \sqrt{180 \times 1} \approx 26.83$, so any damping $\ge 26.83$ eliminates overshoot.
3. **Overlapping intervals in `StaggeredDemo`:** `_width` (`0.25–0.60`) and `_radius` (`0.50–0.80`) overlap between `0.50` and `0.60`, and `_radius` and `_color` (`0.75–1.0`) overlap between `0.75` and `0.80`. Strict sequential intervals: `(0.0, 0.25)`, `(0.25, 0.50)`, `(0.50, 0.75)`, `(0.75, 1.0)`.
4. **`AnimatedBuilder` vs `setState` in `addListener`:** `setState` rebuilds the entire `Scaffold` and `AppBar` on every frame (60–120 fps), whereas `AnimatedBuilder` rebuilds only the small subtree inside its `builder`.

## Part 4 Lab Notes
1. **Two Heroes with the same tag on one screen:** Throws `HeroController` assertion error (`There are multiple heroes that share the same tag within a subtree`) as soon as `Navigator.push` triggers the route transition.
2. **Why `removeItem` needs a builder:** The item has already been removed from `_items`, so `AnimatedList` needs a snapshot builder to keep rendering that outgoing row while its exit animation finishes.
3. **`FadeThroughTransition` vs `SharedAxisTransition`:** `SharedAxisTransition` communicates spatial/directional relationship (e.g. horizontal wizard steps `Back`/`Next`), while `FadeThroughTransition` is used for unrelated peer destinations (like bottom navigation tabs `Inbox` and `Starred`).
4. **Shopping list with `AnimatedGrid`:** Replacing `AnimatedList` with `AnimatedGrid` requires `gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: 2)` and `GlobalKey<AnimatedGridState>()`, laying items out side-by-side in 2 columns instead of a vertical column.

## Part 5 Lab Notes
1. **Removing `super(repaint: progress)` from `WavePainter`:** The wave freezes completely. Setting `shouldRepaint => true` does not help because `shouldRepaint` is only checked when the parent widget rebuilds—and since `CustomDemo` never calls `setState`, `paint()` is never triggered without the `repaint` listenable.
2. **Lottie `fr`, `ip`, `op` duration formula:** `durationSeconds = (op - ip) / fr` (e.g., `(60 - 0) / 30 = 2.0 s`), which matches `composition.duration`.
3. **Rive state machine vs Lottie:** A Rive state machine blends and transitions interactively between states in real time based on boolean/number/trigger inputs, whereas Lottie only plays a fixed linear timeline.
4. **When `CustomPainter` beats Lottie:** Zero external asset file size, dynamic runtime `Theme.of(context)` colors, and rendering live math/data-driven geometry (like waveforms or progress rings).

## Assets & Licenses
- **Lottie (`assets/lottie/like.json`):** Custom Bodymovin/Lottie v5.7.4 vector JSON written for Motion Lab (`fr: 30`, `ip: 0`, `op: 60`, duration = `2.0s`), License: MIT / Public Domain.
- **Rive (`assets/rive/button.riv`):** Rive Official Sample (`https://cdn.rive.app/animations/vehicles.riv`), License: CC BY 4.0 (Rive Community / Sample Assets).

## Checkpoint Questions
1. **Trace one frame of `ExplicitDemo` (`lib/demos/explicit_demo.dart`):** Screen VSync fires `Ticker` → updates `AnimationController` (`_controller.value`) → `CurvedAnimation` (`_turns`) maps linear `t` through `Curves.easeInOut` → `RotationTransition` updates its `Transform` render object (`RenderTransform`) → Skia/Impeller rasterizes the rotated `FlutterLogo`.
2. **Implicit vs Explicit choice:** `ImplicitDemo` uses `AnimatedContainer` because toggling between two states (`_big` true/false) needs no manual playback control; `ExplicitDemo` uses `AnimationController` because the user needs `forward`, `reverse`, `repeat`, `stop`, and slider scrubbing. Switch from implicit to explicit when you need looping, scrubbing, or multi-part synchronization.
3. **`Tween` vs `Curve`:** `Tween` defines the output value range (`begin` to `end`), while `Curve` remaps normalized time $t \in [0, 1]$. For `Tween<double>(begin: 100, end: 200)` at $t = 0.5$: `Curves.linear` gives `150.0`; `Curves.easeIn` starts slow, so its value at $t = 0.5$ is **smaller** than `150.0` (around `131.5`).
4. **`Hero` & `AnimatedList` requirements:** `Hero` needs a matching `tag` on both routes (duplicate tags on the same route throw a `HeroController` assertion error). `AnimatedList` needs its backing `_items` list and `insertItem`/`removeItem` indices kept in sync via `GlobalKey<AnimatedListState>` (mismatch causes wrong items or `RangeError`).
5. **`dispose()` & `vsync`:** Calling `_controller.dispose()` stops and releases the `Ticker` (preventing memory leaks and `"disposed with an active Ticker"` exceptions). `vsync: this` syncs frames to display refresh and mutes the ticker when the route is off-screen, saving CPU/battery.