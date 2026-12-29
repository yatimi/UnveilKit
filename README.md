<h1 align="center">
  <picture>
    <source media="(max-width: 700px)" srcset="Documentation/Cover-mobile.svg" />
    <img src="Documentation/Cover.svg" width="100%" alt="UnveilKit — Reveal effects for SwiftUI" />
  </picture>
</h1>

Add interactive reveal effects to SwiftUI views. Scratch off foil, peel back a
sticker, dissolve a cloud of dust, or reveal a photo with a ripple.

**iOS 17+** · **Swift 6** · **No dependencies** · [Quick start](#quick-start) · [Demo Playground](#demo) · [MIT](LICENSE)

**Guides** · [Scratch](Documentation/Scratch.md) · [Peel](Documentation/Peel.md) · [Dust](Documentation/Dust.md) · [Ripple](Documentation/Ripple.md) · [Text spoilers](#text-spoilers)

| [Scratch](#scratch-cards) | [Peel](#peel-stickers) |
| :---: | :---: |
| [![Scratching away metallic foil reveals mountains at sunset](Documentation/Scratch.gif)](Documentation/Scratch.md) | [![A sticker curls back to reveal a discount code](Documentation/Peel.gif)](Documentation/Peel.md) |

## Installation

The [quick start](#quick-start) works with **0.2.1**. The four card examples
under [Effects](#effects) use APIs from the upcoming **0.3.0** release.

### Stable release

In Xcode, choose **File → Add Package Dependencies** and enter the repository URL.

```text
https://github.com/yatimi/UnveilKit.git
```

Choose **Up to Next Major Version** with **0.2.1** as the minimum and add
**UnveilKit** to your app target. See the [0.2.1 documentation](https://github.com/yatimi/UnveilKit/blob/0.2.1/README.md)
for examples that use only the released API.

### Preview 0.3.0

To try all four effects, clone the [develop branch](https://github.com/yatimi/UnveilKit/tree/develop)
and [run the demo](#demo). To use this checkout in your own app, choose
**Add Local** in Xcode's package dialog and select the folder containing
[Package.swift](Package.swift) instead of adding the remote package.

## Quick start

Wrap a view in a sticker. The content sets the size of the cover.

```swift
import SwiftUI
import UnveilKit

struct RewardCard: View {
    @State private var revealed = false

    var body: some View {
        PeelRevealView(
            isRevealed: $revealed,
            revealLabel: Text("Reveal reward")
        ) {
            Text("Free coffee")
                .font(.title.bold())
                .frame(maxWidth: .infinity, minHeight: 160)
        }
    }
}
```

Drag inward from a corner to reveal the reward. Set `revealed` to `true`
to open the sticker programmatically or `false` to put it back.

## Demo

The **Demo Playground** uses the local package. Start from a checkout of `develop`.

1. Open [UnveilKitDemo.xcodeproj](Examples/UnveilKitDemo/UnveilKitDemo.xcodeproj) in your checkout and run the **UnveilKitDemo** scheme on an iOS simulator.
2. Choose **Scratch**, **Dust**, **Peel** or **Ripple**. Adjust the settings and try the gesture in the live preview.
3. Tap **Code** to inspect the generated SwiftUI view, then **Copy Code**.

The example starts covered and includes sample content. Use the same version
of UnveilKit in your app as in the demo.

See how the demo implements
[Metallic foil](Examples/UnveilKitDemo/UnveilKitDemo/Scratch/FoilExampleView.swift),
[Story spoiler](Examples/UnveilKitDemo/UnveilKitDemo/Scratch/SpoilerExampleView.swift),
[Hidden artwork](Examples/UnveilKitDemo/UnveilKitDemo/Scratch/ArtworkExampleView.swift)
and [Hidden message](Examples/UnveilKitDemo/UnveilKitDemo/Dust/MessageExampleView.swift).

## Effects

All four effects accept a Boolean binding. To try a snippet, replace the
contents of `RewardCard.body` in the [quick start](#quick-start).
Each guide also includes a complete view you can copy into your project.

### Scratch cards

Scratch away about 65% of the foil to reveal the entire reward.

```swift
ScratchRevealView(
    isRevealed: $revealed,
    completion: .automatic(threshold: 0.65),
    revealLabel: Text("Reveal reward")
) {
    Text("Free coffee").frame(maxWidth: .infinity, minHeight: 160)
} cover: {
    FoilCover(tint: .orange)
}
```

[Track progress, clear partial scratches and handle scrolling →](Documentation/Scratch.md)

### Peel stickers

Start with a flat, matte sticker and pull from the left edge.

```swift
PeelRevealView(
    isRevealed: $revealed,
    style: .fold,
    anchor: .left,
    revealLabel: Text("Reveal coupon")
) {
    Text("UNVEIL20").frame(maxWidth: .infinity, minHeight: 160)
}
.peelMaterial(.matte)
.peelRestingLift(0)
```

[Customize the finish, anchor and resting position →](Documentation/Peel.md)

### Dust

Tap to dissolve a field of particles over a blurred view.

```swift
DustRevealView(
    isRevealed: $revealed,
    particles: .dense,
    revealLabel: Text("Reveal message")
) {
    Text("Meet me at noon").frame(maxWidth: .infinity, minHeight: 160)
}
```

[Choose a preset or tune individual particle settings →](Documentation/Dust.md)

### Ripple reveal

Tap anywhere to send a wave across the cover.

```swift
RippleRevealView(
    isRevealed: $revealed,
    style: .wave,
    revealLabel: Text("Reveal reward")
) {
    Text("Free coffee").frame(maxWidth: .infinity, minHeight: 160)
} cover: {
    Rectangle().fill(.indigo.gradient)
        .overlay { Text("Tap to reveal").foregroundStyle(.white) }
}
```

[Compare circle, soft and wave edges and set the origin →](Documentation/Ripple.md)

### Text spoilers

Apply a spoiler directly to `Text`, before padding or backgrounds.

```swift
Text("The stranger was her future self.")
    .dustSpoiler(isRevealed: $revealed, revealLabel: Text("Reveal ending"))
```

Use [`.dustSpoiler`](Documentation/Dust.md#text-spoilers) for a tap or
[`.scratchSpoiler`](Documentation/Scratch.md#text-spoilers) for a tap or scratch.

## Accessibility

Give VoiceOver users a descriptive `revealLabel` such as “Reveal reward”.
Keep the hidden value out of the label.
When you disable tap to reveal, provide an accessible control such as a button.
Reduce Motion skips reveal animations. With Reduce Transparency, `DustRevealView` draws
the background tint over an opaque dark base instead of blurring the content.

> [!IMPORTANT]
> Covered content stays in the view hierarchy. Only supply sensitive values
> after your app has authorized access.
