//
//  SettingsPanel.swift
//  HomeMate
//
//  Created by beyyzgur on 24.12.2026.
//

import SwiftUI

struct SettingsPanel: View {
    @Binding var settings: WashSettings

    var body: some View {
        VStack(spacing: 22) {
            scale(
                "Sıcaklık", unit: "°C",
                values: WashSettings.temperatures, limit: settings.program.maxTemperature,
                selection: $settings.temperature
            ) { $0 == 0 ? "Soğuk" : "\($0)°" }

            scale(
                "Sıkma devri", unit: "dev/dk",
                values: WashSettings.spinSpeeds, limit: settings.program.maxSpinSpeed,
                selection: $settings.spinSpeed
            ) { $0 == 0 ? "Yok" : "\($0)" }

            HStack(spacing: 8) {
                ForEach(WashExtra.allCases, id: \.self) { extra in
                    extraButton(extra)
                }
            }
        }
    }

    private func scale(
        _ title: String,
        unit: String,
        values: [Int],
        limit: Int,
        selection: Binding<Int>,
        text: @escaping (Int) -> String
    ) -> some View {
        VStack(spacing: 6) {
            HStack {
                Text(title)
                Spacer()
                Text(unit)
            }
            .font(.subheadline)
            .foregroundStyle(.secondary)

            HStack(spacing: 0) {
                ForEach(values, id: \.self) { value in
                    let isSelected = value == selection.wrappedValue
                    Button {
                        selection.wrappedValue = value
                    } label: {
                        Text(text(value))
                            .font(.callout.weight(.semibold))
                            .lineLimit(1)
                            .minimumScaleFactor(0.6)
                            .foregroundStyle(isSelected ? Color.white : Color.primary)
                            .frame(maxWidth: .infinity, minHeight: 44)
                            .background(isSelected ? Color.panel : Color.clear, in: .rect(cornerRadius: 12))
                            .contentShape(.rect)
                    }
                    .disabled(value > limit)
                    .opacity(value > limit ? 0.3 : 1)
                    .accessibilityAddTraits(isSelected ? .isSelected : [])
                }
            }
            .background(Color.brand.opacity(0.15), in: .rect(cornerRadius: 12))
            .accessibilityElement(children: .contain)
            .accessibilityLabel(title)
        }
        .buttonStyle(.plain)
        .sensoryFeedback(.selection, trigger: selection.wrappedValue)
    }

    private func extraButton(_ extra: WashExtra) -> some View {
        let isOn = settings.extras.contains(extra)
        return Button {
            settings.extras.formSymmetricDifference([extra])
        } label: {
            Text(extra.title)
                .font(.subheadline.weight(.semibold))
                .lineLimit(1)
                .minimumScaleFactor(0.7)
                .foregroundStyle(isOn ? Color.white : Color.primary)
                .padding(.horizontal, 4)
                .frame(maxWidth: .infinity, minHeight: 44)
                .background(isOn ? Color.panel : Color.clear, in: .rect(cornerRadius: 12))
                .overlay {
                    RoundedRectangle(cornerRadius: 12)
                        .strokeBorder(Color.brand.opacity(isOn ? 0 : 0.5), lineWidth: 1.5)
                }
                .contentShape(.rect)
        }
        .buttonStyle(.plain)
        .accessibilityAddTraits(isOn ? .isSelected : [])
    }
}
