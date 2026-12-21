import SwiftUI

/// Screenshot 2: "Master Fractions Visually".
struct FractionsView: View {
    @Environment(AppState.self) private var appState
    @Environment(StoreManager.self) private var store
    @State private var problem = FractionDivisionProblem.featured
    @State private var revealedPieces = 0
    @State private var practising = false
    @State private var showLimitAlert = false

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 20) {
                    HeroHeader(
                        badgeColor: .gmcGreen,
                        title: "Master Fractions Visually",
                        subtitle: "No guesswork. See the parts & the whole."
                    )
                    WhiteCard {
                        Text("Fraction Division: \(problem.numerator)/\(problem.denominator) ÷ 1/\(problem.unitDenominator) = \(problem.answer)")
                            .font(.title2.bold())

                        VStack(alignment: .leading, spacing: 8) {
                            Text("Whole Unit Bar (\(problem.unitDenominator)/\(problem.unitDenominator))")
                                .font(.subheadline.bold())
                                .foregroundStyle(Color.gmcSubtle)
                            SegmentedBar(total: problem.unitDenominator, filled: problem.unitDenominator, color: .gmcWholeBar)
                        }
                        VStack(alignment: .leading, spacing: 8) {
                            Text("Shaded \(problem.numerator)/\(problem.denominator) Target Bar (\(problem.answer)/\(problem.unitDenominator))")
                                .font(.subheadline.bold())
                                .foregroundStyle(Color.gmcSubtle)
                            SegmentedBar(total: problem.unitDenominator, filled: problem.answer, color: .gmcGreen)
                        }
                        VStack(alignment: .leading, spacing: 8) {
                            Text("1/\(problem.unitDenominator) Unit Step Count = \(revealedPieces) Pieces")
                                .font(.subheadline.bold())
                                .foregroundStyle(Color.gmcSubtle)
                            SegmentedBar(total: problem.unitDenominator, filled: revealedPieces, color: .gmcIndigo, numbered: true)
                        }
                        Button {
                            withAnimation {
                                revealedPieces = min(revealedPieces + 1, problem.answer)
                            }
                        } label: {
                            Label(revealedPieces < problem.answer ? LocalizedStringKey("Count the next piece") : LocalizedStringKey("All pieces counted!"),
                                  systemImage: "hand.tap.fill")
                        }
                        .buttonStyle(PrimaryButtonStyle(color: .gmcIndigo))
                        .disabled(revealedPieces >= problem.answer)

                        Text("\(problem.numerator)/\(problem.denominator) is the same as \(problem.answer)/\(problem.unitDenominator), so \(problem.answer) pieces of 1/\(problem.unitDenominator) fit inside it.")
                            .font(.callout)
                    }

                    Button {
                        withAnimation {
                            problem = .random()
                            revealedPieces = 0
                        }
                    } label: {
                        Label("Show me another problem", systemImage: "shuffle")
                    }
                    .buttonStyle(PrimaryButtonStyle(color: .gmcSky))

                    Button {
                        if store.isPro || appState.freePracticeRemaining() > 0 {
                            practising = true
                        } else {
                            showLimitAlert = true
                        }
                    } label: {
                        Label("Practice: your turn", systemImage: "pencil.and.outline")
                    }
                    .buttonStyle(PrimaryButtonStyle(color: .gmcGreen))
                }
                .readableColumn()
            }
            .gmcBackground()
            .navigationTitle("Fractions")
            .sheet(isPresented: $practising) {
                QuizView(
                    title: "Practice",
                    questions: QuestionFactory.fractionPractice(),
                    tint: .gmcGreen,
                    countsTowardFreeLimit: !store.isPro
                )
            }
            .alert("That's all the free puzzles for today", isPresented: $showLimitAlert) {
                Button("OK", role: .cancel) {}
            } message: {
                Text("Come back tomorrow for more, or ask a grown-up about Global Math Club Pro.")
            }
        }
    }
}
