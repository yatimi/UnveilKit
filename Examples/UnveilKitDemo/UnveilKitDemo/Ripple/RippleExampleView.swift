//
//  RippleExampleView.swift
//  UnveilKitDemo
//
//  Created by Artem Zabihailo on 28.12.2026.
//

import SwiftUI
import UnveilKit

struct RippleExampleView: View {
    @State private var revealed = false
    @State private var settings = Settings()
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize

    private struct Settings {
        var style = RippleStyle.wave
        var origin = Origin.touch
        var finish = RippleArtwork.Finish.gradient
        var duration = 0.55
        var revealsOnTap = true
        var haptics = false
        var x = 0.25
        var y = 0.75

        var rippleOrigin: RippleOrigin {
            switch origin {
            case .touch: .touch
            case .center: .fixed(.center)
            case .topLeading: .fixed(.topLeading)
            case .bottomTrailing: .fixed(.bottomTrailing)
            case .custom: .fixed(UnitPoint(x: x, y: y))
            }
        }
    }

    private enum Origin: String, CaseIterable {
        case touch = "Touch"
        case center = "Center"
        case topLeading = "Top leading"
        case bottomTrailing = "Bottom trailing"
        case custom = "Custom"
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            RippleRevealView(
                isRevealed: $revealed, style: settings.style, origin: settings.rippleOrigin,
                revealsOnTap: settings.revealsOnTap,
                revealAnimation: settings.duration == 0 ? nil : .easeOut(duration: settings.duration),
                hapticsEnabled: settings.haptics, revealLabel: Text("Reveal the landscape")
            ) {
                LandscapeArtworkView().frame(height: 240)
            } cover: {
                RippleArtwork(finish: settings.finish, revealsOnTap: settings.revealsOnTap)
            }
            .clipShape(.rect(cornerRadius: 28))

            ViewThatFits(in: .horizontal) {
                HStack { actions }
                VStack { actions }
            }
            .frame(maxWidth: .infinity)

            Divider()
            Picker("Style", selection: $settings.style) {
                Text("Circle").tag(RippleStyle.circle)
                Text("Soft").tag(RippleStyle.soft)
                Text("Wave").tag(RippleStyle.wave)
            }
            .demoPickerStyle(for: dynamicTypeSize)
            originControls
            Picker("Cover", selection: $settings.finish) {
                ForEach(RippleArtwork.Finish.allCases, id: \.self) { finish in
                    Text(finish.rawValue).tag(finish)
                }
            }
            .demoPickerStyle(for: dynamicTypeSize)

            VStack(alignment: .leading, spacing: 4) {
                let seconds = Text(settings.duration, format: .number.precision(.fractionLength(2)))
                Text("Duration · \(seconds) s")
                    .monospacedDigit()
                    .accessibilityHidden(true)
                Slider(value: $settings.duration, in: 0...1.5, step: 0.05) { Text("Duration") }
                    .accessibilityValue(Text("\(seconds) seconds"))
            }
            Toggle("Reveal on tap", isOn: $settings.revealsOnTap)
            Toggle("Haptics", isOn: $settings.haptics)
            Button("Reset settings", systemImage: "arrow.counterclockwise") {
                settings = Settings()
            }
            .buttonStyle(.bordered)
        }
    }

    @ViewBuilder
    private var actions: some View {
        Button("Reveal", systemImage: "play.fill") { revealed = true }
            .buttonStyle(.borderedProminent)
            .disabled(revealed)
        Button("Reset", systemImage: "arrow.counterclockwise") { revealed = false }
            .buttonStyle(.bordered)
            .disabled(!revealed)
    }

    private var originControls: some View {
        VStack(alignment: .leading, spacing: 8) {
            let layout = dynamicTypeSize.isAccessibilitySize
                ? AnyLayout(VStackLayout(alignment: .leading))
                : AnyLayout(HStackLayout())
            layout {
                Text("Origin").accessibilityHidden(true)
                if !dynamicTypeSize.isAccessibilitySize { Spacer() }
                Picker("Origin", selection: $settings.origin) {
                    ForEach(Origin.allCases, id: \.self) { origin in
                        Text(origin.rawValue).tag(origin)
                    }
                }
                .labelsHidden()
                .fixedSize(horizontal: false, vertical: true)
            }
            if settings.origin == .custom {
                coordinate("Horizontal", value: $settings.x)
                coordinate("Vertical", value: $settings.y)
            }
        }
    }

    private func coordinate(_ label: LocalizedStringKey, value: Binding<Double>) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            let percent = Text(value.wrappedValue, format: .percent.precision(.fractionLength(0)))
            Text("\(Text(label)) · \(percent)")
                .monospacedDigit()
                .accessibilityHidden(true)
            Slider(value: value, in: 0...1, step: 0.05) { Text(label) }
                .accessibilityValue(percent)
        }
    }
}

#Preview { ScrollView { RippleExampleView().padding() } }
