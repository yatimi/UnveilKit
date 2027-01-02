# Scratch cards

[UnveilKit](../README.md) · [Playground source](../Examples/UnveilKitDemo/UnveilKitDemo/Scratch/ScratchDemoView.swift)

Use `ScratchRevealView` when people should uncover a view a little at a time.
The content determines the card size. The cover fills that space.

## Track progress and reset

Use a Boolean binding for a simple [automatic reveal](../README.md#scratch-cards).
Choose `ScratchState` when a person can start over before finishing. Try scratching
part of this card, then tap **Reset**.

```swift
import SwiftUI
import UnveilKit

struct ScratchReward: View {
    @State private var card = ScratchState()
    @State private var progress = 0.0

    var body: some View {
        VStack {
            ScratchRevealView(
                state: $card,
                brushRadius: 28,
                completion: .automatic(threshold: 0.65),
                revealLabel: Text("Reveal reward"),
                onProgressChange: { progress = $0 }
            ) {
                Text("Free coffee")
                    .font(.title.bold())
                    .frame(maxWidth: .infinity, minHeight: 180)
            } cover: {
                FoilCover(tint: .orange, isAnimated: true)
            }
            .clipShape(.rect(cornerRadius: 24))

            ProgressView("Area uncovered", value: progress)
            Button("Reveal all") { card.reveal() }
                .disabled(card.isRevealed)
            Button("Reset") { card.reset() }
        }
    }
}
```

Keep one state per card or spoiler. The view owns the marks. Call `reset()` on
the existing state when reusing a card for another reward. Assigning a fresh
`ScratchState()` can leave previous marks in place. Reset preserves the content's
SwiftUI state and ignores the rest of an active drag until the finger lifts.

## Decide when to open

| Completion | Behavior |
| --- | --- |
| `.manual` (card default) | Scratching clears the cover along the brush path. Call `reveal()` or set the Boolean binding to `true` to open the card. |
| `.automatic(threshold: 0.65)` | Requests a full reveal when estimated coverage reaches 65%. |

Progress estimates the fraction of the card's rectangle that is clear, including
any clipped corners. In manual mode, progress can reach 1 while the card
remains closed. When the card opens, `isRevealed` becomes `true` and progress
reaches 1 even if the cover is still fading. Interaction with the content
starts when the fade finishes. The same timing applies to text spoilers.

`onProgressChange` reports the initial value and subsequent changes. Changing
the completion rule alone doesn't repeat the last value. Automatic opening
can jump straight to 1, so avoid waiting for an exact value like 0.65.
Opening a fully scratched card won't report 1 twice.

A reset reports 0 even if the card is untouched. If you reset and reveal
in the same SwiftUI update, the callback reflects only the final state.
Changing the size or display scale clears partial progress. Only marks on
the new surface count toward automatic opening.

Use a threshold greater than 0 and at most 1. Invalid values disable automatic
opening. A new threshold applies to existing progress. If a custom binding
rejects the request, progress continues and another request requires a new
threshold crossing.

## Brush and cover

The brush radius defaults to 24 points and stays fixed for each gesture,
even if the stroke pauses and resumes. A new radius takes effect on the next gesture.
Tap once to clear a single spot. Replace `FoilCover` in the example with any
opaque SwiftUI artwork. For instance, use this expression inside `cover`.

```swift
Rectangle()
    .fill(.indigo.gradient)
    .overlay { Text("Scratch here").foregroundStyle(.white) }
```

Foil is static by default. Its optional reflection pauses when revealed,
when the scene is inactive and with Reduce Motion. Use a finite, nonrepeating
`revealAnimation` or pass `nil` for instant opening. Reset is immediate.
Set `hapticsEnabled` to `true` to request success feedback, including on
programmatic opening.

## Scrolling and dragging

In a vertical scroll view, swipe up or down to scroll. To scratch or
[peel](Peel.md) vertically, hold briefly before dragging. You can drag
horizontally without waiting. Reverse the directions in a horizontal scroll view.

The drag starts after 24 points of movement, even outside a scroll view.
Scratching includes the path from the initial touch.

## Text spoilers

Apply the modifier to `Text` before adding padding or a background. In
`ScratchReward`, replace the card and progress bar with this text and keep
the two buttons. Remove the unused `progress` property.

```swift
Text("Look under the bridge.")
    .scratchSpoiler(state: $card, revealLabel: Text("Reveal clue"))
    .padding()
```

A tap reveals the entire spoiler. The default brush radius is 12 points.
By default, scratching half the text rectangle (including line spacing)
reveals the rest. Use
`.scratchSpoiler(isRevealed:)` for Boolean control or [dust](Dust.md#text-spoilers)
for a tap-only spoiler.

Give VoiceOver a meaningful action label so people can open the card without
scratching. [Accessibility and privacy](../README.md#accessibility)
