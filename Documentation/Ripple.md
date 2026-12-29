# Ripple reveal

[UnveilKit](../README.md) · [Playground source](../Examples/UnveilKitDemo/UnveilKitDemo/Ripple/RippleExampleView.swift)

`RippleRevealView` reveals content through an expanding circle. It starts at
the tap location or a fixed point and grows to reach the farthest corner.
The content determines the size. Use an opaque cover to conceal it.

## Compare tap and button reveals

Tap near a corner, reset, then press **Reveal answer**. With the default
`.touch` origin, the button opens the cover from the center.

```swift
import SwiftUI
import UnveilKit

struct QuizAnswer: View {
    @State private var revealed = false

    var body: some View {
        VStack {
            Text("Which planet has the shortest day?")
            RippleRevealView(
                isRevealed: $revealed,
                style: .wave,
                revealLabel: Text("Reveal answer")
            ) {
                Text("Jupiter")
                    .font(.largeTitle.bold())
                    .frame(maxWidth: .infinity, minHeight: 180)
            } cover: {
                Rectangle()
                    .fill(.indigo.gradient)
                    .overlay {
                        Label("Tap anywhere", systemImage: "water.waves")
                            .foregroundStyle(.white)
                    }
            }
            .clipShape(.rect(cornerRadius: 24))

            Button(revealed ? "Reset" : "Reveal answer") {
                revealed.toggle()
            }
        }
    }
}
```

## Choose the edge

| Style | Appearance |
| --- | --- |
| `.circle` (default) | A sharp circular cutout |
| `.soft` | A feathered transition between cover and content |
| `.wave` | A highlight that refracts the cover near the moving edge |

Only `.wave` uses a Metal shader for the ripple. Use SwiftUI artwork for its
cover. UIKit-backed views can appear as placeholders. A gradient or pattern
makes the refraction easier to see than a solid color.

## Choose the origin

Add `origin: .fixed(.topLeading)` after `style` to start every reveal at the
same logical corner. For an off-center reveal, use
`origin: .fixed(UnitPoint(x: 0.3, y: 0.8))`.

Fixed points follow the layout direction. Coordinates are clamped to 0...1.
If either coordinate is nonfinite, the ripple starts at the center.
With `.touch`, VoiceOver and programmatic reveals also start at the center.
Changes to the style or origin apply to the next reveal.

## Animation and interaction

- Setting the binding to `true` requests a reveal. An initially open view
  skips the animation. Setting it to `false` immediately restores the cover,
  even during a reveal.
- Interaction with the content starts when the animation finishes, including
  any spring settling. Use a finite, nonrepeating `revealAnimation`. The default
  eases out over 0.55 seconds. Pass `nil` for an instant reveal.
- Reduce Motion skips the animation. Leaving the active scene during a reveal
  finishes it immediately.
- Set `hapticsEnabled: true` to request success feedback on opening, including
  programmatic reveals.

For button-only control, set `revealsOnTap: false` and keep an accessible
button like the one above. Remove the tap hint from the cover.
[Accessibility and privacy](../README.md#accessibility)
