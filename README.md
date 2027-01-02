<h1 align="center">
  <picture>
    <source media="(max-width: 700px)" srcset="Documentation/Cover-mobile.svg" />
    <img src="Documentation/Cover.svg" width="100%" alt="UnveilKit — Reveal effects for SwiftUI" />
  </picture>
</h1>

<p align="center">
  Scratch off foil, peel back a sticker, or tap to reveal SwiftUI views and text.
</p>

<p align="center">
  <strong>iOS 17+</strong> · <strong>Swift 6</strong> · <strong>No dependencies</strong><br>
  <a href="#installation">Install</a> · <a href="#quick-start">Quick start</a> · <a href="#demo">Playground</a> · <a href="LICENSE">MIT</a>
</p>

<p align="center">
  <a href="Documentation/Scratch.md">Scratch</a> · <a href="Documentation/Peel.md">Peel</a> · <a href="Documentation/Dust.md">Dust</a> · <a href="Documentation/Ripple.md">Ripple</a> · <a href="#text-spoilers">Spoilers</a>
</p>

<p align="center">
  <a href="Documentation/Scratch.md"><img src="Documentation/Scratch.gif" width="348" alt="Scratch — gold foil scratches away to reveal a free coffee reward" /></a>
  <a href="Documentation/Peel.md"><img src="Documentation/Peel.gif" width="348" alt="Peel — a sticker curls back to reveal a discount code" /></a><br>
  <a href="Documentation/Dust.md"><img src="Documentation/Dust.gif" width="348" alt="Dust — drifting particles dissolve to reveal a mountain landscape" /></a>
  <a href="Documentation/Ripple.md"><img src="Documentation/Ripple.gif" width="348" alt="Ripple — a wave spreads from a tap to reveal the landscape" /></a>
</p>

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

Try all four effects in the **Demo Playground** and copy a SwiftUI view with your settings.

In a checkout of `develop`, open [UnveilKitDemo.xcodeproj](Examples/UnveilKitDemo/UnveilKitDemo.xcodeproj)
and run the **UnveilKitDemo** scheme on an iOS simulator.

<p align="center">
  <a href="Documentation/Playground/Gallery.png"><picture>
    <source media="(max-width: 730px)" srcset="Documentation/Playground/Gallery.png" width="348" />
    <img src="Documentation/Playground/Gallery.png" width="230" alt="Gallery — choose Scratch, Dust, Peel or Ripple under Playgrounds" />
  </picture></a>
  <a href="Documentation/Playground/Customize.png"><picture>
    <source media="(max-width: 730px)" srcset="Documentation/Playground/Customize.png" width="348" />
    <img src="Documentation/Playground/Customize.png" width="230" alt="Customize — Ripple with the Soft style selected and a gradient cover" />
  </picture></a>
  <a href="Documentation/Playground/CopyCode.png"><picture>
    <source media="(max-width: 730px)" srcset="Documentation/Playground/CopyCode.png" width="348" />
    <img src="Documentation/Playground/CopyCode.png" width="230" alt="Copy Code — the generated RippleRevealView uses the soft style and a fixed center origin" />
  </picture></a>
</p>

1. Under **Playgrounds**, choose **Ripple**.
2. Select **Soft**, set **Origin** to **Center**, then tap the cover.
3. Tap **Code** to see `style: .soft` and `origin: .fixed(.center)`, then tap **Copy Code**.

The example starts covered. Use the same UnveilKit version as the demo and replace the sample content.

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

The binding updates when a reveal starts. Touches and VoiceOver can reach
the content once the reveal animation finishes. Reset immediately disables
interaction and hides the content from VoiceOver.

Reduce Motion skips reveal animations. Leaving the active scene finishes
an ongoing reveal immediately. With Reduce Transparency, `DustRevealView` draws
the background tint over an opaque dark base instead of blurring the content.

> [!IMPORTANT]
> Covered content stays in the view hierarchy. Only supply sensitive values
> after your app has authorized access.
