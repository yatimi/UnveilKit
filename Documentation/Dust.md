# Dust

[UnveilKit](../README.md) · [Playground source](../Examples/UnveilKitDemo/UnveilKitDemo/Dust/DustExampleView.swift)

Use `DustRevealView` to blur a whole view. Use `.dustSpoiler` to hide just the
text and keep its background visible. Both accept the same particle settings.

## Give each surface its own binding

Tap the card or the clue to open them independently. The content sets the
size of the card. The spoiler follows the lines of the text.

```swift
import SwiftUI
import UnveilKit

struct HiddenDestination: View {
    @State private var destinationOpen = false
    @State private var clueOpen = false

    var body: some View {
        VStack(spacing: 20) {
            DustRevealView(
                isRevealed: $destinationOpen,
                color: .mint,
                background: .indigo,
                particles: .dense,
                revealLabel: Text("Reveal destination")
            ) {
                Label("Lisbon", systemImage: "airplane")
                    .font(.largeTitle)
                    .frame(maxWidth: .infinity, minHeight: 160)
            }
            .clipShape(.rect(cornerRadius: 24))

            Text("Look for the yellow tram.")
                .dustSpoiler(
                    isRevealed: $clueOpen,
                    particles: .subtle,
                    revealLabel: Text("Reveal clue")
                )

            Button("Hide both") {
                destinationOpen = false
                clueOpen = false
            }
        }
    }
}
```

## Choose a preset

| Preset | Appearance |
| --- | --- |
| `.subtle` | Fewer, smaller particles that move more slowly |
| `.standard` | The default field when you omit `particles` |
| `.dense` | Larger particles with a higher emission rate |

Presets are values. To change one setting while keeping the others, add this
property to `HiddenDestination` and replace `particles: .dense` with
`particles: quietDust`.

```swift
private var quietDust: DustParticleConfiguration {
    var particles = DustParticleConfiguration.dense
    particles.driftSpeed = 0.4
    return particles
}
```

To set all four values, use this expression in place of `.dense`.

```swift
DustParticleConfiguration(
    density: 1.4,
    sizeScale: 1.2,
    driftSpeed: 0.8,
    sizeVariation: 0.5
)
```

Each multiplier starts at 1 relative to the defaults for that surface. Rendering
clamps finite values to these ranges and substitutes 1 for nonfinite values.

| Setting | Range | Effect |
| --- | --- | --- |
| `density` | 0.25–2 | Emission scales with area up to 2,400 particles per second per surface. |
| `sizeScale` | 0.5–2 | Scales particle diameter. |
| `driftSpeed` | 0–3 | Changes movement independently of reveal duration. At zero, particles still appear and fade. |
| `sizeVariation` | 0–2 | Changes the spread around the scaled diameter. Zero gives every particle the same size. |

## Color and motion

`color` tints particles and defaults to white on cards. `background` tints
the blur. Colors and silhouettes may show through. With Reduce Transparency,
the card draws the tint over an opaque dark base.

- Changing `color` replaces the entire field immediately while the cover is visible.
- Changing `particles` affects new particles as older ones fade. Pass
  `isAnimated: false` to freeze the field. A frozen field updates immediately.
- Use a finite, nonrepeating `revealAnimation` for the backing fade. The content
  becomes interactive when the fade finishes. Particles can take up to a
  second to dissolve independently. Pass `nil` to skip both effects.
  Reduce Motion freezes the field and skips the reveal animation.
- Particle settings changed during a reveal apply the next time the cover appears. Set the
  binding to `false` to restore it immediately.

## Text spoilers

Apply `.dustSpoiler` directly to `Text` before adding padding or backgrounds.
Here `revealAnimation` fades in the text. Links become interactive after the fade.
The default tint is `.primary`. Give the clue its own `revealLabel` so VoiceOver
can identify it without reading the answer. For scratch gestures, use
[`.scratchSpoiler`](Scratch.md#text-spoilers).

For button-only control, set `revealsOnTap: false` and provide an accessible
button that sets the corresponding binding to `true`.
[Accessibility and privacy](../README.md#accessibility)
