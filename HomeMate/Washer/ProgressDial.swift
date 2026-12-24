//
//  ProgressDial.swift
//  HomeMate
//
//  Created by beyyzgur on 24.12.2026.
//

import SwiftUI

struct ProgressDial: View {
    let washer: WasherState

    private var progress: Double {
        guard washer.totalMinutes > 0 else { return 0 }
        return 1 - Double(washer.remainingMinutes) / Double(washer.totalMinutes)
    }

    var body: some View {
        ZStack {
            ticks
                .foregroundStyle(Color.panelLine)
            ticks
                .foregroundStyle(.white)
                .mask {
                    Circle()
                        .trim(from: 0, to: progress)
                        .stroke(style: StrokeStyle(lineWidth: 24))
                        .rotationEffect(.degrees(-90))
                        .padding(8)
                        .animation(.linear(duration: 1), value: progress)
                }
            Circle()
                .fill(.black.opacity(0.25))
                .padding(32)
                .offset(y: 7)
            Circle()
                .fill(Color.knob)
                .padding(32)
            VStack(spacing: 0) {
                Text(washer.remainingMinutes.hoursAndMinutes)
                    .font(.system(size: 54, weight: .semibold))
                    .monospacedDigit()
                    .contentTransition(.numericText(countsDown: true))
                    .animation(.snappy, value: washer.remainingMinutes)
                Text(washer.status == .paused ? "duraklatıldı" : "kaldı")
                    .font(.subheadline.weight(.medium))
            }
            .foregroundStyle(Color.panel)
            .dynamicTypeSize(...DynamicTypeSize.xLarge)
        }
        .frame(width: 240, height: 240)
        .frame(maxWidth: .infinity)
        .frame(height: 268)
        .accessibilityElement()
        .accessibilityLabel("Kalan süre")
        .accessibilityValue("\(washer.remainingMinutes) dakika")
    }

    private var ticks: some View {
        ZStack {
            ForEach(0..<60, id: \.self) { index in
                Capsule()
                    .frame(width: 3.5, height: 16)
                    .offset(y: -112)
                    .rotationEffect(.degrees(Double(index) * 6 + 3))
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
}
