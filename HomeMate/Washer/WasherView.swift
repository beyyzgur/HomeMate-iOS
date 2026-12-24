//
//  WasherView.swift
//  HomeMate
//
//  Created by beyyzgur on 24.12.2026.
//

import SwiftUI

struct WasherView: View {
    @Bindable var viewModel: WasherViewModel

    var body: some View {
        VStack(spacing: 0) {
            panel
            ScrollView {
                Group {
                    if let washer = runningWasher {
                        WashReadings(washer: washer)
                    } else {
                        SettingsPanel(settings: $viewModel.settings)
                            .disabled(!viewModel.canPerform(.start))
                    }
                }
                .padding(.horizontal, 24)
                .padding(.vertical, 20)
            }
            .scrollBounceBehavior(.basedOnSize)
        }
        .safeAreaInset(edge: .bottom) { controls }
        .background(Color(.systemBackground))
        .animation(.smooth, value: viewModel.washer?.status)
        .sensoryFeedback(.success, trigger: viewModel.washer?.status) { _, new in new == .finished }
        .onAppear { viewModel.connect() }
    }

    // MARK: - Mavi panel

    private var panel: some View {
        VStack(spacing: 8) {
            HStack {
                Text("HomeMate")
                Spacer()
                transportMenu
            }
            .font(.subheadline.weight(.medium))
            .padding(.vertical, -12)

            HStack(alignment: .top) {
                VStack(alignment: .leading, spacing: 2) {
                    Text(headline)
                        .font(.largeTitle.bold())
                    Text(detail)
                        .font(.subheadline)
                        .foregroundStyle(Color.panelText)
                }
                Spacer()
                if isReachable, runningWasher == nil {
                    VStack(alignment: .trailing, spacing: 2) {
                        Text(viewModel.settings.minutes.hoursAndMinutes)
                            .font(.largeTitle.bold())
                            .monospacedDigit()
                        Text("saat")
                            .font(.subheadline)
                            .foregroundStyle(Color.panelText)
                    }
                    .accessibilityElement()
                    .accessibilityLabel("Süre \(viewModel.settings.minutes) dakika")
                }
            }
            .lineLimit(1)
            .minimumScaleFactor(0.7)
            .dynamicTypeSize(...DynamicTypeSize.xxLarge)

            if let washer = runningWasher {
                ProgressDial(washer: washer)
            } else {
                ProgramDial(program: $viewModel.settings.program)
                    .disabled(!viewModel.canPerform(.start))
                    .opacity(isReachable ? 1 : 0.45)
            }
        }
        .foregroundStyle(.white)
        .padding(.horizontal, 24)
        .padding(.top, 8)
        .padding(.bottom, 12)
        .background(Color.panel.ignoresSafeArea(edges: .top))
    }

    private var transportMenu: some View {
        Menu {
            Picker("Bağlantı", selection: Binding(
                get: { viewModel.transport },
                set: { viewModel.switchTransport(to: $0) }
            )) {
                ForEach(Transport.allCases, id: \.self) { transport in
                    Label(transport.title, systemImage: transport.icon)
                }
            }
        } label: {
            HStack(spacing: 6) {
                Image(systemName: viewModel.transport.icon + (isReachable ? "" : ".slash"))
                Text(statusTitle)
                Image(systemName: "chevron.down")
                    .font(.caption2.bold())
            }
            .frame(minHeight: 44)
            .contentShape(.rect)
        }
        .accessibilityLabel("\(viewModel.transport.title), \(statusTitle)")
        .accessibilityHint("Bağlantı türünü değiştirir")
    }

    // MARK: - Düğmeler

    private var controls: some View {
        HStack(spacing: 10) {
            Button {
                viewModel.perform(mainAction)
            } label: {
                Text(mainAction.title)
                    .foregroundStyle(viewModel.canPerform(mainAction) ? Color.white : Color.secondary)
                    .frame(maxWidth: .infinity, minHeight: 60)
                    .background(
                        viewModel.canPerform(mainAction) ? Color.button : Color(.tertiarySystemFill),
                        in: .rect(cornerRadius: 16)
                    )
            }
            .disabled(!viewModel.canPerform(mainAction))

            if viewModel.canPerform(.stop) {
                Button {
                    viewModel.perform(.stop)
                } label: {
                    Text(WasherAction.stop.title)
                        .padding(.horizontal, 22)
                        .frame(minHeight: 60)
                        .overlay {
                            RoundedRectangle(cornerRadius: 16)
                                .strokeBorder(lineWidth: 2)
                        }
                        .contentShape(.rect)
                }
            }
        }
        .font(.title3.bold())
        .buttonStyle(.plain)
        .padding(.horizontal, 24)
        .padding(.vertical, 8)
        .background(Color(.systemBackground))
    }

    // MARK: - Ekranda gösterilecek değerler

    private var isReachable: Bool {
        viewModel.connectionStatus == .connected && viewModel.isWasherOnline
    }

    private var runningWasher: WasherState? {
        guard isReachable, let washer = viewModel.washer,
              washer.status == .running || washer.status == .paused else { return nil }
        return washer
    }

    private var mainAction: WasherAction {
        switch runningWasher?.status {
        case .running: .pause
        case .paused: .resume
        default: .start
        }
    }

    private var statusTitle: String {
        guard isReachable else { return "Bağlı değil" }
        return switch viewModel.washer?.status {
        case .running: "Çalışıyor"
        case .paused: "Duraklatıldı"
        case .finished: "Bitti"
        case .idle, nil: "Hazır"
        }
    }

    private var headline: String {
        switch viewModel.connectionStatus {
        case .connecting: viewModel.transport == .wifi ? "Bağlanıyor…" : "Makine aranıyor…"
        case .disconnected: "Bağlantı yok"
        case .bluetoothOff: "Bluetooth kapalı"
        case .bluetoothDenied: "Bluetooth izni yok"
        case .bluetoothUnsupported: "Bluetooth yok"
        case .connected where !viewModel.isWasherOnline: "Makine kapalı"
        case .connected: (runningWasher?.program ?? viewModel.settings.program).title
        }
    }

    private var detail: String {
        switch viewModel.connectionStatus {
        case .connecting where viewModel.transport == .bluetooth: return "Telefonunu makineye yaklaştır"
        case .connecting, .disconnected: return "Kendiliğinden yeniden denenecek"
        case .bluetoothOff: return "Bağlanmak için Bluetooth'u aç"
        case .bluetoothDenied: return "Ayarlar'da HomeMate'e izin ver"
        case .bluetoothUnsupported: return "Bu cihaz desteklemiyor, Wi-Fi'ı seç"
        case .connected: break
        }
        if !viewModel.isWasherOnline { return "Açılınca burada görünecek" }
        if viewModel.washer?.status == .finished { return "Çamaşırların hazır" }
        return (runningWasher?.program ?? viewModel.settings.program).detail
    }
}

private struct WashReadings: View {
    let washer: WasherState

    var body: some View {
        VStack(spacing: 44) {
            HStack(spacing: 6) {
                ForEach(WashPhase.allCases, id: \.self) { phase in
                    let isCurrent = phase == washer.phase
                    VStack(alignment: .leading, spacing: 8) {
                        Capsule()
                            .fill(isCurrent ? Color.panel : Color.brand.opacity(0.15))
                            .frame(height: 8)
                        Text(phase.title)
                            .fontWeight(isCurrent ? .bold : .medium)
                            .foregroundStyle(isCurrent ? Color.primary : Color.secondary)
                    }
                    .accessibilityElement(children: .combine)
                    .accessibilityAddTraits(isCurrent ? .isSelected : [])
                }
            }
            HStack(alignment: .top) {
                reading("\(washer.temperature)°", "Su sıcaklığı")
                reading("\(washer.drumSpeed)", "Tambur, dev/dk")
            }
        }
        .animation(.smooth, value: washer.phase)
    }

    private func reading(_ value: String, _ title: String) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(value)
                .font(.system(size: 60, weight: .semibold))
                .monospacedDigit()
                .lineLimit(1)
                .minimumScaleFactor(0.6)
                .contentTransition(.numericText())
                .animation(.snappy, value: value)
            Text(title)
                .foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .accessibilityElement(children: .combine)
    }
}

#Preview {
    WasherView(viewModel: WasherViewModel { _ in FakeConnection() })
}
