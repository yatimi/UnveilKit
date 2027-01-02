# Peel stickers

[UnveilKit](../README.md) · [Playground source](../Examples/UnveilKitDemo/UnveilKitDemo/Peel/PeelExampleView.swift)

Wrap the content in `PeelRevealView`. The [quick start](../README.md#quick-start)
uses a Boolean binding and the built-in rose and peach sticker. Use a position
binding to leave the sticker partially open.

## Control the resting position

```swift
import SwiftUI
import UnveilKit

struct CouponSticker: View {
    @State private var position = 0.0

    var body: some View {
        VStack {
            PeelRevealView(
                position: $position,
                style: .curl(radius: 24),
                anchor: .left,
                revealLabel: Text("Reveal coupon")
            ) {
                Text("UNVEIL20")
                    .font(.title.monospaced())
                    .frame(maxWidth: .infinity, minHeight: 160)
            } cover: {
                PeelCover(startColor: .mint, endColor: .cyan)
                    .overlay { Text("Pull right").foregroundStyle(.black) }
            }
            .peelMaterial(.matte)
            .peelRestingLift(0.5)

            Slider(value: $position, in: 0...1) {
                Text("Sticker position")
            }
            Button("Reset") { position = 0 }
        }
    }
}
```

Move the slider halfway, then make a short pull and release. The sticker
returns to the slider position. The binding holds the resting value throughout
the drag. A completed pull writes 1. Interaction with the content starts
when the opening animation finishes, including any spring settling. Moving
the slider below 1 blocks interaction immediately, even during a reveal.

The release threshold measures the drag itself. With `anchor: .left` and the
default threshold, pull right by 38% of the card width, even when the slider
is halfway across.

Use 0 for closed and 1 for open. The view clamps finite values for display
and shows a closed sticker for nonfinite values.

## Shape and gesture

| Setting | Default | Try |
| --- | --- | --- |
| `style` | `.curl()` | The bend radius defaults to 16 points. Choose `.fold` for a sharp crease. |
| `anchor` | `.automatic` | Choose a physical corner such as `.bottomRight` or an edge such as `.left` for a straight strip. |
| `revealThreshold` | 0.38 | Pull inward by this fraction of the card span along the pull direction, then release. |
| `cornerRadius` | 24 points | Use 0 for square corners on the card and folded back. |

Automatic anchoring starts at the bottom right and picks the nearest corner
at touch-down. The threshold must be greater than 0 and at most 1. Other
values fall back to 0.38. Lowering it leaves the 24-point drag minimum intact.
In a [scroll view](Scratch.md#scrolling-and-dragging), hold briefly before
pulling along the scroll direction.

## Finish and lighting

Apply `.peelMaterial` and `.peelRestingLift` directly to `PeelRevealView`,
before general modifiers such as `.padding()`. Replace `.matte` in the example
with this material to add a mint tint and stronger reflections.

```swift
PeelMaterial(
    backTint: .mint.opacity(0.6),
    shadowIntensity: 0.6,
    highlightIntensity: 1.4
)
```

- `.glossy` preserves the original highlights and shadows.
- `.matte` removes reflections from the bend and `PeelCover` while retaining
  shadows and curved shading. Custom artwork keeps its own finish.
- The back stays opaque. Tint opacity controls the strength of the color.
  White preserves the paper color.
- Shadow and highlight intensities multiply the original lighting. Use 0
  to remove either effect or 1 for its original strength. Rendering clamps
  finite values to 0...2 and uses 1 for nonfinite values.

## Closed appearance and motion

The default lift of 1 can expose part of the content at rest. Use 0 for a flat
sticker or 0.5 for half the initial pull. Rendering clamps the lift to 0...1
and uses 1 for nonfinite values. This leaves the position and threshold unchanged.

Keep the cover opaque. Add labels to the cover so they move with the sticker.
Prefer SwiftUI artwork because UIKit-backed views may render as placeholders
in the shader.

Use a finite, nonrepeating `revealAnimation` or pass `nil` for instant opening
and reset. Reduce Motion skips automatic animations. Set `hapticsEnabled: true`
to request feedback on opening.
Give VoiceOver an action label that keeps the coupon secret.
[Accessibility and privacy](../README.md#accessibility)
