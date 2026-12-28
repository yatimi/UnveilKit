//
//  PeelExampleView.swift
//  UnveilKitDemo
//
//  Created by Artem Zabihailo on 12.12.2026.
//

import SwiftUI
import UnveilKit

struct PeelExampleView: View {
    @State private var settings = Settings()
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize

    private struct Settings {
        var curled = true
        var anchor = PeelAnchor.automatic
        var palette = Palette.sunrise
        var radius = 16.0
        var material = PeelMaterial.glossy
        var restingLift = 1.0

        var style: PeelStyle { curled ? .curl(radius: radius) : .fold }
    }

    private enum Palette: String, CaseIterable {
        case aurora = "Aurora"
        case sunrise = "Sunrise"
        case lilac = "Lilac"

        var colors: (Color, Color) {
            switch self {
            case .aurora: (.init(red: 0.39, green: 0.96, blue: 0.83), .init(red: 0.48, green: 0.58, blue: 1))
            case .sunrise: (.init(red: 1, green: 0.50, blue: 0.76), .init(red: 1, green: 0.76, blue: 0.36))
            case .lilac: (.init(red: 0.64, green: 0.50, blue: 1), .init(red: 1, green: 0.78, blue: 0.95))
            }
        }
    }

    private var controlLayout: AnyLayout {
        dynamicTypeSize.isAccessibilitySize
            ? AnyLayout(VStackLayout(alignment: .leading))
            : AnyLayout(HStackLayout())
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            Picker("Bend", selection: $settings.curled) {
                Text("Fold").tag(false)
                Text("Curl").tag(true)
            }
            .peelPickerStyle(for: dynamicTypeSize)

            PeelCard(
                anchor: settings.anchor, style: settings.style,
                material: settings.material, restingLift: settings.restingLift,
                colors: settings.palette.colors, controlLayout: controlLayout
            )

            Divider()
            PeelMaterialControls(material: $settings.material, restingLift: $settings.restingLift)
            Divider()
            controlLayout {
                Text("Pull from").accessibilityHidden(true)
                if !dynamicTypeSize.isAccessibilitySize { Spacer() }
                Menu {
                    Picker("Pull from", selection: $settings.anchor) {
                        ForEach(PeelAnchor.allCases, id: \.self) { position in
                            Text(position.title).tag(position)
                        }
                    }
                } label: {
                    HStack {
                        Text(settings.anchor.title)
                        Image(systemName: "chevron.up.chevron.down").font(.caption)
                    }
                    .fixedSize(horizontal: false, vertical: true)
                }
                .accessibilityLabel("Pull from")
                .accessibilityValue(Text(settings.anchor.title))
            }
            Picker("Palette", selection: $settings.palette) {
                ForEach(Palette.allCases, id: \.self) { palette in
                    Text(palette.rawValue).tag(palette)
                }
            }
            .peelPickerStyle(for: dynamicTypeSize)
            if settings.curled {
                controlLayout {
                    Text("Curl radius").accessibilityHidden(true)
                    Slider(value: $settings.radius, in: 6...32, step: 1) {
                        Text("Curl radius")
                    }
                    .accessibilityValue(Text("\(Int(settings.radius)) points"))
                    Text("\(Int(settings.radius)) pt")
                        .monospacedDigit()
                        .foregroundStyle(.secondary)
                        .accessibilityHidden(true)
                }
            }
            Button("Reset settings", systemImage: "arrow.counterclockwise") {
                settings = Settings()
            }
            .buttonStyle(.bordered)
        }
    }
}

extension Picker {
    @ViewBuilder
    func peelPickerStyle(for size: DynamicTypeSize) -> some View {
        if size.isAccessibilitySize {
            pickerStyle(.menu)
        } else {
            pickerStyle(.segmented)
        }
    }
}

private extension PeelAnchor {
    var title: String {
        switch self {
        case .automatic: "Nearest corner"
        case .topLeft: "Top left"
        case .topRight: "Top right"
        case .bottomLeft: "Bottom left"
        case .bottomRight: "Bottom right"
        case .left: "Left edge"
        case .right: "Right edge"
        case .top: "Top edge"
        case .bottom: "Bottom edge"
        @unknown default: "Other"
        }
    }
}

#Preview { ScrollView { PeelExampleView().padding() } }
