import SwiftUI

struct DiceView: View {
    @StateObject private var viewModel = DiceViewModel()

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 22) {
                    instructionSection
                    diceCard
                    motionStatus
                    controls
                    demoSection
                    historySection
                    errorSection
                }
                .padding()
            }
            .navigationTitle("Shake Dice")
            .onDisappear {
                viewModel.stop()
            }
        }
    }

    private var instructionSection: some View {
        VStack(spacing: 8) {
            Image(systemName: "iphone.gen3.radiowaves.left.and.right")
                .font(.system(size: 42))
                .foregroundStyle(.tint)

            Text("Shake to roll the dice")
                .font(.title2.bold())

            Text("Tap Start, then shake your phone once. The cooldown prevents one shake from creating several rolls.")
                .font(.subheadline)
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
        }
    }

    private var diceCard: some View {
        VStack(spacing: 8) {
            Text(viewModel.diceFace)
                .font(.system(size: 120))
                .accessibilityLabel(viewModel.resultText)

            Text(viewModel.resultText)
                .font(.title3.bold())
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 24)
        .background(
            RoundedRectangle(cornerRadius: 22)
                .fill(.secondary.opacity(0.08))
        )
    }

    private var motionStatus: some View {
        VStack(spacing: 8) {
            Label(
                viewModel.isRunning ? "Running" : "Stopped",
                systemImage: viewModel.isRunning ? "wave.3.right" : "pause.circle"
            )
            .font(.headline)
            .foregroundStyle(viewModel.isRunning ? .green : .secondary)

            Text(viewModel.statusText)
                .font(.subheadline)
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)

            Text("Acceleration: \(viewModel.magnitudeText)")
                .font(.caption.monospacedDigit())
                .foregroundStyle(.secondary)
        }
    }

    private var controls: some View {
        VStack(spacing: 12) {
            HStack(spacing: 12) {
                Button {
                    viewModel.start()
                } label: {
                    Label("Start", systemImage: "play.fill")
                        .frame(maxWidth: .infinity)
                }
                .buttonStyle(.borderedProminent)
                .disabled(viewModel.isRunning)

                Button {
                    viewModel.stop()
                } label: {
                    Label("Stop", systemImage: "stop.fill")
                        .frame(maxWidth: .infinity)
                }
                .buttonStyle(.bordered)
                .disabled(!viewModel.isRunning)
            }

            Button {
                viewModel.reset()
            } label: {
                Label("Reset", systemImage: "arrow.counterclockwise")
                    .frame(maxWidth: .infinity)
            }
            .buttonStyle(.bordered)
        }
    }

    private var demoSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Toggle(
                "Demo Mode",
                isOn: Binding(
                    get: { viewModel.isDemoMode },
                    set: { viewModel.setDemoMode($0) }
                )
            )
            .fontWeight(.semibold)

            Text("Demo Mode lets the app work in the Simulator without real motion data.")
                .font(.caption)
                .foregroundStyle(.secondary)

            if viewModel.isDemoMode {
                Button {
                    viewModel.simulateShake()
                } label: {
                    Label("Simulate Shake", systemImage: "dice.fill")
                        .frame(maxWidth: .infinity)
                }
                .buttonStyle(.borderedProminent)
            }
        }
        .padding()
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(.secondary.opacity(0.08))
        )
    }

    @ViewBuilder
    private var historySection: some View {
        if !viewModel.rollHistory.isEmpty {
            VStack(alignment: .leading, spacing: 10) {
                Text("Recent Rolls")
                    .font(.headline)

                ForEach(viewModel.rollHistory) { roll in
                    HStack {
                        Text(roll.face)
                            .font(.title2)
                        Text("Rolled \(roll.value)")
                        Spacer()
                        Text(roll.rolledAt, style: .time)
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding()
            .background(
                RoundedRectangle(cornerRadius: 16)
                    .fill(.secondary.opacity(0.08))
            )
        }
    }

    @ViewBuilder
    private var errorSection: some View {
        if let errorMessage = viewModel.errorMessage {
            Label(errorMessage, systemImage: "exclamationmark.triangle.fill")
                .font(.subheadline)
                .foregroundStyle(.red)
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding()
                .background(
                    RoundedRectangle(cornerRadius: 14)
                        .fill(.red.opacity(0.10))
                )
        }
    }
}

#Preview {
    DiceView()
}
