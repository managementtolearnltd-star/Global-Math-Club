import SwiftUI

/// Runs a set of questions one at a time, records each answer and reports the score.
struct QuizView: View {
    let title: LocalizedStringKey
    let questions: [QuizQuestion]
    let tint: Color
    var countsTowardFreeLimit = false
    var onFinish: (Int) -> Void = { _ in }

    @Environment(AppState.self) private var appState
    @Environment(\.dismiss) private var dismiss

    @State private var index = 0
    @State private var input = ""
    @State private var score = 0
    @State private var showHint = false
    @State private var result: AnswerResult?
    @State private var finished = false
    @FocusState private var focused: Bool

    private enum AnswerResult: Equatable {
        case correct
        case wrong(Int)
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 20) {
                    if finished {
                        finishedCard
                    } else if index < questions.count {
                        questionCard(questions[index])
                    }
                }
                .readableColumn()
            }
            .gmcBackground()
            .navigationTitle(title)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Close") { dismiss() }
                }
            }
        }
    }

    private func questionCard(_ question: QuizQuestion) -> some View {
        WhiteCard {
            ProgressBarRow(
                label: Text("Question \(index + 1) of \(questions.count)"),
                value: Double(index) / Double(max(questions.count, 1)),
                color: tint
            )
            Text(question.prompt)
                .font(.title3.bold())
                .fixedSize(horizontal: false, vertical: true)
            TextField("Your answer", text: $input)
                .keyboardType(.numberPad)
                .textFieldStyle(.roundedBorder)
                .font(.title2)
                .focused($focused)
                .disabled(result != nil)
                .onAppear { focused = true }

            if showHint {
                Label {
                    Text(question.hint)
                } icon: {
                    Image(systemName: "lightbulb.fill").foregroundStyle(Color.gmcAmber)
                }
                .font(.callout)
            }

            switch result {
            case .correct:
                Label("Correct! Great thinking.", systemImage: "checkmark.circle.fill")
                    .foregroundStyle(Color.gmcGreen)
                    .font(.headline)
            case .wrong(let answer):
                Label {
                    Text("Not quite. The answer is \(answer).")
                } icon: {
                    Image(systemName: "xmark.circle.fill")
                }
                .foregroundStyle(Color.gmcRed)
                .font(.headline)
            case nil:
                EmptyView()
            }

            if result == nil {
                Button("Check", action: { check(question) })
                    .buttonStyle(PrimaryButtonStyle(color: tint))
                    .disabled(Int(input.trimmingCharacters(in: .whitespaces)) == nil)
                if !showHint {
                    Button("Show a hint") { showHint = true }
                        .frame(maxWidth: .infinity)
                }
            } else {
                Button(index + 1 < questions.count ? LocalizedStringKey("Next question") : LocalizedStringKey("See my score"), action: next)
                    .buttonStyle(PrimaryButtonStyle(color: tint))
            }
        }
    }

    private var finishedCard: some View {
        WhiteCard {
            Text("Round complete!")
                .font(.title.bold())
            Text("You scored \(score) out of \(questions.count).")
                .font(.title3)
            ProgressBarRow(
                label: Text("Score"),
                value: Double(score) / Double(max(questions.count, 1)),
                color: tint
            )
            Button("Done") {
                onFinish(score)
                dismiss()
            }
            .buttonStyle(PrimaryButtonStyle(color: tint))
        }
    }

    private func check(_ question: QuizQuestion) {
        guard let value = Int(input.trimmingCharacters(in: .whitespaces)) else { return }
        let isCorrect = value == question.answer
        if isCorrect { score += 1 }
        result = isCorrect ? .correct : .wrong(question.answer)
        appState.record(question.skill, correct: isCorrect)
        if countsTowardFreeLimit { appState.usePractice() }
    }

    private func next() {
        if index + 1 < questions.count {
            index += 1
            input = ""
            result = nil
            showHint = false
            focused = true
        } else {
            finished = true
        }
    }
}
