//
//  ProgramDial.swift
//  HomeMate
//
//  Created by beyyzgur on 24.12.2026.
//

import SwiftUI

struct ProgramDial: View {
    @Binding var program: WasherProgram

    @State private var rotation: Double

    private static let programs = WasherProgram.allCases
    private static let step = 360 / Double(programs.count)
    private static let firstAngle = -67.5

    init(program: Binding<WasherProgram>) {
        _program = program
        _rotation = State(initialValue: Self.angle(of: program.wrappedValue))
    }

    var body: some View {
        ZStack {
            ForEach(Self.programs, id: \.self) { item in
                marker(for: item)
                label(for: item)
            }
            knob
        }
        .frame(maxWidth: .infinity)
        .frame(height: 268)
        .dynamicTypeSize(...DynamicTypeSize.xLarge)
        .sensoryFeedback(.selection, trigger: program)
        .onChange(of: program) { _, new in
            let turn = (Self.angle(of: new) - rotation).remainder(dividingBy: 360)
            withAnimation(.snappy(extraBounce: 0.2)) { rotation += turn }
        }
    }

    private var knob: some View {
        ZStack {
            Circle()
                .fill(.black.opacity(0.25))
                .offset(y: 7)
            Circle()
                .fill(.white)
            Circle()
                .stroke(Color.knobRidge, style: StrokeStyle(lineWidth: 10, dash: [2, 4.05]))
                .padding(5)
            Circle()
                .fill(Color.knob)
                .padding(16)
            Capsule()
                .fill(Color.brand)
                .frame(width: 46, height: 8)
                .offset(x: 50)
                .rotationEffect(.degrees(rotation))
        }
        .frame(width: 164, height: 164)
        .contentShape(.circle)
        .gesture(
            DragGesture(minimumDistance: 0)
                .onChanged { select(at: $0.location) }
        )
        .accessibilityHidden(true)
    }

    private func marker(for item: WasherProgram) -> some View {
        Circle()
            .fill(item == program ? Color.white : Color.panelText)
            .frame(width: 8, height: 8)
            .offset(Self.offset(of: item, radius: 101))
            .accessibilityHidden(true)
    }

    private func label(for item: WasherProgram) -> some View {
        let isOnRight = cos(Self.angle(of: item) * .pi / 180) > 0
        let offset = Self.offset(of: item, radius: 114)
        return Button {
            program = item
        } label: {
            Text(item.title)
                .fontWeight(item == program ? .bold : .medium)
                .foregroundStyle(item == program ? Color.white : Color.panelText)
                .fixedSize()
                .padding(.horizontal, 6)
                .frame(minHeight: 44)
                .contentShape(.rect)
        }
        .buttonStyle(.plain)
        .accessibilityAddTraits(item == program ? .isSelected : [])
        .fixedSize()
        .frame(width: 0, alignment: isOnRight ? .leading : .trailing)
        .offset(offset)
    }

    private func select(at location: CGPoint) {
        let angle = atan2(location.y - 82, location.x - 82) * 180 / .pi
        let index = Int(((angle - Self.firstAngle) / Self.step).rounded())
        let count = Self.programs.count
        let selected = Self.programs[(index + count) % count]
        if selected != program { program = selected }
    }

    private static func angle(of program: WasherProgram) -> Double {
        firstAngle + step * Double(programs.firstIndex(of: program) ?? 0)
    }

    private static func offset(of program: WasherProgram, radius: Double) -> CGSize {
        let radians = angle(of: program) * .pi / 180
        return CGSize(width: cos(radians) * radius, height: sin(radians) * radius)
    }
}
