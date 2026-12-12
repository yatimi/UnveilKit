# UnveilKit

Scratch cards, tap-to-reveal effects and text spoilers for SwiftUI.

**iOS 17+** · **Swift 6** · **No dependencies** · [Demo](#demo) · [MIT](LICENSE)

![Scratching away metallic foil reveals a sunset over indigo mountains](Documentation/Scratch.gif)

| To reveal… | Use |
| --- | --- |
| A reward beneath a scratchable cover | [`ScratchRevealView`](#scratch-cards) with `FoilCover` or your own view |
| Any view behind drifting particles | [`DustRevealView`](#dust) |
| Just the text, leaving the background visible | [`.dustSpoiler` or `.scratchSpoiler`](#text-spoilers) |

## Installation

In Xcode, choose **File → Add Package Dependencies** and enter the repository URL.

```text
https://github.com/yatimi/UnveilKit.git
```

Choose **Up to Next Major Version** starting at **0.1.0** and add **UnveilKit**
to your app target. For a private repository, sign in with a GitHub account
that has access.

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
                FoilCover(tint: .orange, isAnimated: !revealed)
            }
            .clipShape(.rect(cornerRadius: 24))

            Button(revealed ? "Reset" : "Reveal all") {
                revealed.toggle()
            }
        }
    }
}
```

Every effect uses a Boolean binding. Set it to `true` to reveal the content
or back to `false` to restore the cover. To reset a partially scratched card
while the binding is still `false`, change the card’s `.id`. When replacing a
message, reset the binding and use `.id(message.id)` to clear any previous strokes.

| Option | Default | What it controls |
| --- | --- | --- |
| `brushRadius` | 24 points | Size of the brush |
| `completion` | `.manual` | Whether the card opens automatically at a threshold |
| `onProgressChange` | No action | Reports approximate coverage while scratching and 1 when fully revealed |
| `hapticsEnabled` | `false` | Success feedback when the card opens |

Replace `FoilCover` with a gradient, an image or any custom SwiftUI cover.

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
Reduce Motion disables animations. Reduce Transparency replaces the dust
blur with the color you set for `background`.

**Privacy** · Covered content stays in the view hierarchy. Only supply sensitive
content after your app has granted access.

## Demo

Open [UnveilKitDemo.xcodeproj](Examples/UnveilKitDemo/UnveilKitDemo.xcodeproj)
in Xcode and run the **UnveilKitDemo** scheme. Explore six examples, including
[custom foil](Examples/UnveilKitDemo/UnveilKitDemo/Scratch/FoilExampleView.swift),
[manual reveal](Examples/UnveilKitDemo/UnveilKitDemo/Scratch/ArtworkExampleView.swift)
and a [tappable text spoiler](Examples/UnveilKitDemo/UnveilKitDemo/Dust/MessageExampleView.swift).
