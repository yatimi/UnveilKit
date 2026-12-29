<h1 align="center">
  <picture>
    <source media="(max-width: 700px)" srcset="Documentation/Cover-mobile.svg" />
    <img src="Documentation/Cover.svg" width="100%" alt="UnveilKit — Reveal effects for SwiftUI" />
  </picture>
</h1>

Scratch cards, peelable stickers, tap-to-reveal effects and text spoilers for SwiftUI.

**iOS 17+** · **Swift 6** · **No dependencies** · [Demo](#demo) · [MIT](LICENSE)

![Scratching away metallic foil reveals a sunset over indigo mountains](Documentation/Scratch.gif)

| To reveal… | Use |
| --- | --- |
| A reward beneath a scratchable cover | [`ScratchRevealView`](#scratch-cards) with `FoilCover` or your own view |
| A code under a peelable sticker | [`PeelRevealView`](#peel-stickers) |
| A view with a circle expanding from a tap | [`RippleRevealView`](#ripple-reveal) |
| Any view behind drifting particles | [`DustRevealView`](#dust) |
| Just the text, leaving the background visible | [`.dustSpoiler` or `.scratchSpoiler`](#text-spoilers) |

## Installation

In Xcode, choose **File → Add Package Dependencies** and enter the repository URL.

```text
https://github.com/yatimi/UnveilKit.git
```

Choose **Up to Next Major Version** starting at **0.2.0** and add **UnveilKit**
to your app target. The scrolling behavior described below requires 0.2.1 or later.

To use a local checkout, choose **Add Local** and select the folder containing
[Package.swift](Package.swift).

## Scratch cards

The content sets the card’s size. The `cover` closure supplies the layer you
scratch away. This example reveals the whole reward once you’ve scratched 65%.

```swift
import SwiftUI
import UnveilKit

struct RewardCard: View {
    @State private var revealed = false

    var body: some View {
        VStack {
            ScratchRevealView(
                isRevealed: $revealed,
                completion: .automatic(threshold: 0.65),
                revealLabel: Text("Reveal reward")
            ) {
                Text("Free coffee")
                    .font(.title.bold())
                    .frame(maxWidth: .infinity, minHeight: 180)
            } cover: {
                FoilCover(tint: .orange, isAnimated: true)
            }
            .clipShape(.rect(cornerRadius: 24))

            Button(revealed ? "Reset" : "Reveal all") {
                revealed.toggle()
            }
        }
    }
}
```

Every effect accepts a Boolean binding. Set it to `true` to reveal the content
or back to `false` to restore the cover.

| Option | Default | What it controls |
| --- | --- | --- |
| `brushRadius` | 24 points | Size of the brush |
| `completion` | `.manual` | Whether the card opens automatically at a threshold |
| `onProgressChange` | No action | Reports approximate coverage while scratching and 1 when fully revealed |
| `hapticsEnabled` | `false` | Success feedback when the card opens |

If your binding rejects automatic opening, progress updates continue. The card
waits for the next threshold crossing before requesting another reveal.

Replace `FoilCover` with a gradient, an image or any custom SwiftUI cover.

### Resetting partial scratches

With the development version, use `ScratchState` to clear marks while the card
is still covered. Reset keeps the content’s SwiftUI state and ignores the rest
of an active drag until you lift your finger.

```swift
struct ResettableCard: View {
    @State private var card = ScratchState()

    var body: some View {
        VStack {
            ScratchRevealView(state: $card) {
                Text("Free coffee").frame(maxWidth: .infinity, minHeight: 180)
            } cover: {
                FoilCover()
            }

            Button("Reveal all") { card.reveal() }
                .disabled(card.isRevealed)
            Button("Reset") { card.reset() }
        }
    }
}
```

Use one state per card or text spoiler. For text, pass the binding to
`.scratchSpoiler(state: $card)`. To clear marks when reusing a view for another
message, call `reset()` on its existing state. Assigning a fresh `ScratchState()`
can leave the previous marks in place.

### Scrolling and dragging

In a scrollable view, swipe along the scroll direction to move the list.
To scratch or peel in that direction, hold briefly before dragging. You can
also drag across the scroll direction without waiting. A drag starts after
24 points of movement, including outside scroll views. Tap a scratch card
to erase one brush mark, or tap a scratch spoiler to reveal the whole text.

## Peel stickers

![A rose and peach sticker curls back to reveal a discount code](Documentation/Peel.gif)

The content sets the sticker size. Drag inward from any corner or set
`revealed` to `true`. Set it back to `false` to replace the sticker.

```swift
PeelRevealView(isRevealed: $revealed, revealLabel: Text("Reveal code")) {
    Text("UNVEIL20")
        .font(.title.monospaced())
        .frame(maxWidth: .infinity, minHeight: 160)
}
```

The default sticker curls with a 16-point radius. For a sharp fold, a fixed
edge and a custom cover, use the same binding with a second view builder.

```swift
PeelRevealView(
    isRevealed: $revealed,
    style: .fold,
    anchor: .left,
    revealThreshold: 0.5
) {
    Text("Free coffee").frame(maxWidth: .infinity, minHeight: 160)
} cover: {
    FoilCover(tint: .orange)
        .overlay { Text("Pull right").foregroundStyle(.black) }
}
```

| Option | Default | What it controls |
| --- | --- | --- |
| `style` | `.curl()` | Use `.curl(radius: 24)` for a wider highlight or `.fold` for a crease |
| `anchor` | `.automatic` | Nearest corner at touch-down, a fixed corner, or a straight edge |
| `revealThreshold` | 0.38 | Inward travel relative to the card span along the pull direction |
| `cornerRadius` | 24 points | Rounding of the card and the folded back |
| `revealAnimation` | Ease in and out | Pass `nil` for immediate changes |
| `hapticsEnabled` | `false` | Request success feedback on opening |

Lowering `revealThreshold` changes when a recognized drag opens the sticker.
The [24-point drag minimum](#scrolling-and-dragging) still applies.

Use `PeelCover(startColor:endColor:)` to change the finish. Keep the cover
opaque and decorative. The lifted corner exposes part of the content at rest.
For a slider, use `PeelRevealView(position: $position)` with a `Double` from 0
to 1. A short drag returns to the selected position. A completed drag sets it to 1.

### Sticker material and resting lift

The development version adds two modifiers to both `PeelRevealView` initializers.
Apply them before general view modifiers like `.padding()`.

```swift
PeelRevealView(isRevealed: $revealed, anchor: .bottomRight) {
    Text("Free coffee").frame(maxWidth: .infinity, minHeight: 160)
}
.peelMaterial(.matte)
.peelRestingLift(0)
```

The default `.glossy` material preserves the original finish. `.matte` removes
reflections from the bend and the built-in `PeelCover` while keeping the shadows
and curved shading. Custom artwork keeps its own finish.

```swift
let material = PeelMaterial(
    backTint: .mint.opacity(0.6),
    shadowIntensity: 0.6,
    highlightIntensity: 1.4
)
```

Pass the value to `.peelMaterial(material)`. The back stays opaque as you
reduce the tint's opacity. White preserves the original paper color.
Shadow and highlight intensities multiply the original lighting. Use 0 to
remove either effect or 1 for the original strength. Rendering clamps finite
intensities to 0...2 and uses 1 for nonfinite values.

`.peelRestingLift(0)` lays the closed sticker flat. A value of 0.5 halves
the initial pull, and 1 keeps the original corner or edge lift. Finite values
are clamped to 0...1 and nonfinite values use 1. The setting preserves the
selected anchor, drag threshold and position binding.

## Ripple reveal

The development version adds `RippleRevealView`. Tap anywhere on the cover
to open a circle from that point. The content sets the size of the card.

```swift
@State private var revealed = false

var body: some View {
    RippleRevealView(
        isRevealed: $revealed,
        style: .wave,
        revealLabel: Text("Reveal reward")
    ) {
        Text("Free coffee")
            .font(.title.bold())
            .frame(maxWidth: .infinity, minHeight: 180)
    } cover: {
        Rectangle().fill(.indigo.gradient)
            .overlay {
                Label("Tap to reveal", systemImage: "water.waves")
                    .foregroundStyle(.white)
            }
    }
    .clipShape(.rect(cornerRadius: 24))
}
```

| Style | Edge |
| --- | --- |
| `.circle` (default) | A sharp circle |
| `.soft` | A feathered circle |
| `.wave` | A refracted band of light on the cover |

Use opaque SwiftUI artwork to conceal the content. Only `.wave` uses a Metal
shader for the ripple. UIKit-backed views in its cover may render as placeholders.

The default `origin: .touch` uses the center for VoiceOver and programmatic
reveals. Choose `.fixed(.topLeading)` or `.fixed(UnitPoint(x: 0.3, y: 0.8))` to
always start at a relative position. Fixed points follow the layout direction.
Changes to style and origin apply to the next reveal.

Set `revealed` to true to open, or false to immediately restore the cover,
even during an animation. With `revealsOnTap: false`, provide an accessible
external control. Content becomes interactive when the animation finishes,
including any spring settling. If the scene becomes inactive during a reveal,
the cover opens immediately.
Use a finite, nonrepeating `revealAnimation` or pass `nil` for an instant reveal.
Reduce Motion also skips the animation. Set `hapticsEnabled: true` to request
success feedback when the binding changes to true.

## Dust

Tap anywhere on the cover to dissolve the particles and fade out the blur.
Reuse the same `revealed` binding from the scratch card example.

```swift
DustRevealView(isRevealed: $revealed, revealLabel: Text("Reveal reward")) {
    Text("Free coffee")
        .font(.title.bold())
        .frame(maxWidth: .infinity, minHeight: 180)
}
```

Set `color` to tint the particles and `background` to tint the blur.
To open the cover only from a button, pass `revealsOnTap: false` and update
the binding from the button’s action.

### Particle presets

The development version supports `.subtle`, `.standard` and `.dense` on both
cards and text spoilers. Omitting `particles` keeps the standard appearance.
Use a separate binding such as `@State private var messageRevealed = false`
to reveal the message independently of the card.

```swift
DustRevealView(isRevealed: $revealed, particles: .dense) {
    Image("Landscape").resizable().scaledToFit()
}

Text("Look under the bridge.")
    .dustSpoiler(isRevealed: $messageRevealed, particles: .subtle)
```

Customize any preset or build a configuration from scratch. Each value
multiplies the defaults for the surface, so 1 leaves that setting unchanged.

```swift
let particles = DustParticleConfiguration(
    density: 1.4, sizeScale: 1.2, driftSpeed: 0.8, sizeVariation: 0.5
)
```

| Multiplier | Range | Effect |
| --- | --- | --- |
| `density` | 0.25–2 | Emission relative to area, capped at 2,400 particles per second per surface |
| `sizeScale` | 0.5–2 | Particle diameter |
| `driftSpeed` | 0–3 | Movement speed, independent of the reveal duration |
| `sizeVariation` | 0–2 | Spread relative to the scaled diameter. Zero gives every particle the same size |

Rendering clamps values to these ranges and uses 1 for nonfinite values.
With `driftSpeed: 0`, particles still appear and fade. Pass `isAnimated: false`
to freeze the covered field. Reduce Motion also skips the reveal animation.

While the cover animates, new particles use the updated settings as older
particles fade. A frozen cover updates immediately. Changes made during
the reveal apply the next time you hide the content.

## Text spoilers

Apply a spoiler directly to `Text`, before padding or backgrounds. Tap the dust
to reveal the message. The text keeps its natural line breaks.

```swift
Text("The stranger was her future self.")
    .dustSpoiler(isRevealed: $revealed)
```

With `.scratchSpoiler`, tap to reveal or scratch away 50% of the area.

```swift
Text("Look under the bridge.")
    .scratchSpoiler(isRevealed: $revealed)
```

## Accessibility

Give VoiceOver a descriptive `revealLabel` so people can open a cover without
scratching. If you disable tap-to-reveal, provide an accessible external control.
Reduce Motion disables animations. With Reduce Transparency, `DustRevealView` draws
your `background` color over an opaque dark base instead of using blur.

**Privacy** · Covered content stays in the view hierarchy. Only supply sensitive
content after your app has granted access.

## Demo

Open [UnveilKitDemo.xcodeproj](Examples/UnveilKitDemo/UnveilKitDemo.xcodeproj)
in Xcode and run the **UnveilKitDemo** scheme. Choose a playground to adjust the
[scratch brush and cover](Examples/UnveilKitDemo/UnveilKitDemo/Scratch/ScratchDemoView.swift),
[dust particles](Examples/UnveilKitDemo/UnveilKitDemo/Dust/DustExampleView.swift),
[sticker material and position](Examples/UnveilKitDemo/UnveilKitDemo/Peel/PeelExampleView.swift)
or [ripple style and origin](Examples/UnveilKitDemo/UnveilKitDemo/Ripple/RippleExampleView.swift).

Tap **Code** to preview a SwiftUI view with your settings, then **Copy Code** to
copy it. The example starts covered and uses sample content. Use the same
UnveilKit version as the demo in your app.

The **Examples** section also shows metallic foil, manual scratching and two
ways to hide text.
