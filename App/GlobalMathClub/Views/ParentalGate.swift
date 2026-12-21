import SwiftUI

/// Apple Kids Category parental gate: an adult-level multiplication question.
struct ParentalGateView: View {
    var onSuccess: () -> Void

    @Environment(\.dismiss) private var dismiss
    @State private var a = Int.random(in: 13...29)
    @State private var b = Int.random(in: 6...9)
    @State private var input = ""
    @State private var showWrong = false
    @FocusState private var focused: Bool

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    VStack(alignment: .leading, spacing: 12) {
                        Text("Ask a grown-up")
                            .font(.title2.bold())
                        Text("This area is for parents and teachers. Please answer the question to continue.")
                            .foregroundStyle(.secondary)
                        Text(verbatim: "\(a) × \(b) = ?")
                            .font(.largeTitle.bold())
                            .accessibilityLabel(Text("What is \(a) × \(b)?"))
                    }
                    .padding(.vertical, 6)
                    TextField("Answer", text: $input)
                        .keyboardType(.numberPad)
                        .font(.title2)
                        .focused($focused)
                    if showWrong {
                        Text("That's not right. Here is a new question.")
                            .foregroundStyle(Color.gmcRed)
                    }
                }
                Section {
                    Button("Continue", action: check)
                        .disabled(input.isEmpty)
                }
            }
            .navigationTitle("Grown-ups only")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
            }
            .onAppear { focused = true }
        }
    }

    private func check() {
        if Int(input.trimmingCharacters(in: .whitespaces)) == a * b {
            onSuccess()
            dismiss()
        } else {
            showWrong = true
            input = ""
            a = Int.random(in: 13...29)
            b = Int.random(in: 6...9)
        }
    }
}

/// Wraps a whole tab so it only opens after the parental gate. It locks again when the tab is left.
struct GrownUpsOnly<Content: View>: View {
    @ViewBuilder var content: () -> Content

    @State private var unlocked = Self.skipGateForScreenshots
    @State private var showGate = false

    /// Debug builds only: `-gmcUnlockGrownUps YES` skips the gate for automated screenshots.
    private static var skipGateForScreenshots: Bool {
        #if DEBUG
        return UserDefaults.standard.bool(forKey: "gmcUnlockGrownUps")
        #else
        return false
        #endif
    }

    var body: some View {
        Group {
            if unlocked {
                content()
            } else {
                VStack(spacing: 18) {
                    Image(systemName: "lock.fill")
                        .font(.system(size: 44))
                        .foregroundStyle(Color.gmcPurple)
                    Text("For grown-ups")
                        .font(.title.bold())
                        .foregroundStyle(.white)
                    Text("Teachers and parents can continue after a quick check.")
                        .multilineTextAlignment(.center)
                        .foregroundStyle(Color.white.opacity(0.7))
                    Button("Continue") { showGate = true }
                        .buttonStyle(PrimaryButtonStyle(color: .gmcPurple))
                        .frame(maxWidth: 280)
                }
                .padding(32)
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .gmcBackground()
            }
        }
        .sheet(isPresented: $showGate) {
            ParentalGateView { unlocked = true }
        }
        .onDisappear { unlocked = Self.skipGateForScreenshots }
    }
}
