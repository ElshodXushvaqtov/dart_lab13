# Motion Lab — Lab 13 notes

Student: Elshodbek Xushvaqtov (240444)

---

## Asset sources and licences

| File | Source (URL) | Author | Licence |
| --- | --- | --- | --- |
| `assets/lottie/heart.json` | [LottieFiles animation](https://app.lottiefiles.com/animation/2baf5a5b-df01-412e-aeb8-ef017e4b642a) | Merce | [Lottie Simple License](https://lottiefiles.com/page/license) |
| `assets/rive/switch.riv` | [Smiley Switch, Rive Marketplace](https://rive.app/marketplace/850-1653-smiley-switch/) | guidorosso | [CC BY 4.0](https://creativecommons.org/licenses/by/4.0/) |

Rive state machine used: `Simple SM`, input: `Toggle` (bool).

---

## Part 1 · Setup

**Decision tree, first question.** "Is my animation more like a drawing? Does my animation involve layout movement far beyond standard primitives like rows and columns?" If yes, use a package like Lottie, or `CustomPainter`. If no, the next questions help choose between implicit and explicit.

**Which three T2 rows use a controller that you never create yourself?**
- 3 · Pre-canned (`OpenContainer`, `PageTransitionSwitcher`)
- 8 · Shared element (`Hero`)
- 10 · Animated list (`AnimatedList`, `AnimatedGrid`)

The controller is inside the widget, or it belongs to the page route.

**With `timeDilation = 5.0`, what else became slow?** The page transition when opening a demo and going back. The ripple on the list tiles is slower too.

---

## Part 2 · Implicit and tween

**T4: what `Curves.easeOutBack` adds.** It is used on `AnimatedAlign`. The icon goes a little past its target and then comes back, so the movement feels springy.

**T5: removing the `ValueKey`.** The number changes instantly, with no fade or scale. Both children are `Text` widgets without a key, so `AnimatedSwitcher` thinks it is still the same child.

**Tap the FAB twice quickly.** The box turns around smoothly. It does not jump or restart. An implicit animation starts from the value that is on screen now.

**`begin: 0.5` in the tween demo.** `begin` is used only on the first build: when the screen opens, the logo moves from 0.5 to 0. After that `begin` is ignored, and each animation starts from the current value.

**Which curve goes past the end and comes back?** `elasticOut`. It is still a tween between two values. The curve goes above 1 for a moment, so the value passes `end`, but it finishes exactly at `end`.

---

## Part 3 · Explicit, staggered and physics

**Repeat without `_controller.dispose()`, then go back.** The console shows:
`_ExplicitDemoState#xxxxx(ticker active) was disposed with an active Ticker.`
The cause is the missing `_controller.dispose()` line. The screen was closed while the ticker was still running because of `repeat()`.

**`damping: 12` → `damping: 30`.** With 12, the card passes the centre and wobbles. With 30, it returns without wobbling. Critical damping = 2 × √(180 × 1) ≈ **26.8**, so any damping of 26.8 or more gives no overshoot.

**Which parts run at the same time?** Width (0.25–0.6) and radius (0.5–0.8) overlap from 0.5 to 0.6. Radius and colour (0.75–1.0) also overlap, from 0.75 to 0.8. To run them strictly one after another: opacity 0.0–0.25, width 0.25–0.5, radius 0.5–0.75, colour 0.75–1.0.

**Why `AnimatedBuilder` and not `setState` in `addListener`?** `AnimatedBuilder` rebuilds only the part inside its `builder`. `setState` runs the whole `build` method again on every frame, including the Scaffold and AppBar.

---

## Part 4 · Hero, Material motion and lists

**Two Heroes with the same tag on one screen.** Nothing happens at first. The error appears when navigating to another page:
`There are multiple heroes that share the same tag within a subtree.`

**Why does `removeItem` need a builder?** The item is already deleted from `_items`, but it must stay on screen while it animates out. The list cannot read it from `_items` any more, so the builder draws it one last time.

**FadeThrough or SharedAxis?** `SharedAxisTransition` shows that two screens are next to each other, so it is used for the onboarding steps. `FadeThroughTransition` is for screens that are not related, so it is used for the Inbox and Starred tabs.

**T14: what changed for `AnimatedGrid`.**
- The key is `GlobalKey<AnimatedGridState>`.
- The grid needs a `gridDelegate` with 2 columns.
- `insertItem` and `removeItem` work the same way.
- Removed items use `ScaleTransition` instead of `SizeTransition`, because grid cells have a fixed size.

---

## Part 5 · Custom and designer-made

**Remove `super(repaint: progress)`.** The wave stops moving. `shouldRepaint` is checked only when the widget is rebuilt with a new painter. Here nothing rebuilds on each frame, so returning `true` does not help.

**Lottie `fr`, `ip`, `op`.** Length = (op − ip) / fr. In `heart.json`: fr = 29.97, ip = 0, op = 30, so (30 − 0) / 29.97 ≈ **1.0 s**. This matches `composition.duration`.

**One thing Rive can do that Lottie cannot.** A Rive state machine reacts to inputs (bool, number, trigger) and changes state while it runs. A Lottie file has one fixed timeline.

**When is `CustomPainter` better than Lottie?**
- When the drawing depends on data, like a progress ring.
- When it must use the theme colours.
- When the shape is simple, so a few lines of code are smaller than a JSON file.

---

## Checkpoint questions

**1. Trace one frame of the explicit demo.**
1. The screen refreshes and Flutter calls the **`Ticker`**. It is created through `vsync: this` in `explicit_demo.dart`.
2. The Ticker tells the **`AnimationController`** (`explicit_demo.dart`) how much time has passed, and the controller calculates its new value.
3. The **`CurvedAnimation`** `_turns` (`explicit_demo.dart`) applies `Curves.easeInOut` to that value.
4. The **`RotationTransition`** (in `build`, `explicit_demo.dart`) listens to `_turns` and rebuilds with the new angle.
5. The **render object** (`RenderTransform`, created inside Flutter in `widgets/basic.dart`) gets the new rotation, and the logo is painted rotated.

**2. Implicit or explicit.**
- Implicit: `ImplicitDemo`. The box only changes between two states after a tap, so no controller is needed.
- Explicit: `ExplicitDemo`. It needs forward, reverse, repeat, stop and the slider.
- Switch to explicit when the animation must repeat, stop, be controlled, or run several steps on one timeline.

**3. Tween and Curve.** A Tween decides which values are used, from begin to end. A Curve decides how fast the value changes over time. For 100 to 200 at half the duration, `Curves.linear` gives **150**. `Curves.easeIn` gives a smaller value, about 131.5, because it starts slowly.

**4. What Hero and AnimatedList need.**
- A Hero needs another Hero with the **same tag** on the other page. Without it, there is no flight, only the normal page transition. Two Heroes with the same tag on one page give an error when navigating.
- `AnimatedList` needs a **GlobalKey**, and `insertItem` or `removeItem` must be called with the same index for every change in the data. Otherwise the list shows the wrong item or throws a RangeError.

**5. dispose and vsync.**
- The controller owns a Ticker. Without `dispose()`, the Ticker can keep running after the screen is closed. In debug this gives the "active Ticker" error, and in release it is a memory leak.
- `vsync` connects the controller to the screen refresh and pauses it when the screen is not visible. This prevents hidden animations from wasting CPU and battery.

---

## Part 6 · Firebase (individual)

Done in a separate project in the `firebase_check/` folder of this repository (tag `p6-firebase`). Firebase project: `dartlab13`, platform: Web.
