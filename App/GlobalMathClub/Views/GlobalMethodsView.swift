import SwiftUI

/// Screenshot 1: "3 Ways to Solve 1 Problem".
struct GlobalMethodsView: View {
    @Environment(AppState.self) private var appState
    @Environment(StoreManager.self) private var store
    @State private var problem = MultiplicationProblem.featured
    @State private var practising = false
    @State private var showLimitAlert = false

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 20) {
                    HeroHeader(
                        badgeColor: .gmcAmber,
                        title: "3 Ways to Solve 1 Problem",
                        subtitle: "Compare Singapore, China & US visual logic"
                    )
                    WhiteCard {
                        Text("\(problem.a) × \(problem.b) = \(problem.product) (Visual Breakdown)")
                            .font(.title2.bold())
                        SingaporeBarModelSection(problem: problem)
                        Divider()
                        ChineseNumberSenseSection(problem: problem)
                        Divider()
                        AreaGridSection(problem: problem)
                    }
                    Button {
                        withAnimation { problem = .random() }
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
                    .buttonStyle(PrimaryButtonStyle(color: .gmcAmber))
                }
                .readableColumn()
            }
            .gmcBackground()
            .navigationTitle("Global Methods")
            .sheet(isPresented: $practising) {
                QuizView(
                    title: "Practice",
                    questions: QuestionFactory.multiplicationPractice(),
                    tint: .gmcAmber,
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

struct MethodTitle: View {
    let title: LocalizedStringKey
    let color: Color

    var body: some View {
        HStack(spacing: 8) {
            Circle().fill(color).frame(width: 12, height: 12)
            Text(title).font(.headline)
        }
    }
}

/// Singapore: `b` equal units of `a`, grouped as tens and ones.
struct SingaporeBarModelSection: View {
    let problem: MultiplicationProblem

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            MethodTitle(title: "Singapore Bar Model (Proportional Units)", color: .gmcAmber)
            Text("\(problem.b) equal units, each worth \(problem.a)")
                .font(.subheadline)
                .foregroundStyle(Color.gmcSubtle)
            HStack(spacing: 3) {
                ForEach(0..<problem.b, id: \.self) { unit in
                    RoundedRectangle(cornerRadius: 4)
                        .fill(unit < problem.bTens ? Color.gmcAmber : Color.gmcAmber.opacity(0.5))
                }
            }
            .frame(height: 34)
            .accessibilityHidden(true)
            Text("\(problem.bTens) units: \(problem.a) × \(problem.bTens) = \(problem.tensGroupTotal)")
            Text("\(problem.bOnes) units: \(problem.a) × \(problem.bOnes) = \(problem.onesGroupTotal)")
            Text("All units together: \(problem.tensGroupTotal) + \(problem.onesGroupTotal) = \(problem.product)")
                .bold()
        }
        .font(.callout)
        .accessibilityElement(children: .combine)
    }
}

/// China: break the number apart along place value, plus the halve-and-double shortcut.
struct ChineseNumberSenseSection: View {
    let problem: MultiplicationProblem

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            MethodTitle(title: "Chinese Number Sense (Base-10 Split)", color: .gmcGreen)
            Text(verbatim: "\(problem.a) × \(problem.b) = \(problem.a) × \(problem.bTens) + \(problem.a) × \(problem.bOnes)")
            Text(verbatim: "= \(problem.tensGroupTotal) + \(problem.onesGroupTotal) = \(problem.product)")
                .bold()
            GeometryReader { proxy in
                HStack(spacing: 3) {
                    RoundedRectangle(cornerRadius: 8)
                        .fill(Color.gmcGreen)
                        .frame(width: max(proxy.size.width * Double(problem.tensGroupTotal) / Double(problem.product) - 3, 0))
                        .overlay(Text(verbatim: "\(problem.tensGroupTotal)").font(.caption.bold()).foregroundStyle(.white))
                    RoundedRectangle(cornerRadius: 8)
                        .fill(Color.gmcGreen.opacity(0.55))
                        .overlay(Text(verbatim: "\(problem.onesGroupTotal)").font(.caption.bold()).foregroundStyle(.white))
                }
            }
            .frame(height: 34)
            .accessibilityHidden(true)
            if let shortcut = problem.halveAndDouble {
                Label {
                    Text("Shortcut: halve and double. \(shortcut.0) × \(shortcut.1) = \(problem.product)")
                } icon: {
                    Image(systemName: "bolt.fill").foregroundStyle(Color.gmcAmber)
                }
                .font(.callout.weight(.medium))
            }
        }
        .font(.callout)
        .accessibilityElement(children: .combine)
    }
}

/// US: the area of a rectangle split into four partial products.
struct AreaGridSection: View {
    let problem: MultiplicationProblem

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            MethodTitle(title: "US Area Grid Model", color: .gmcBlue)
            Text(verbatim: "(\(problem.aTens) + \(problem.aOnes)) × (\(problem.bTens) + \(problem.bOnes))")
            AreaGrid(problem: problem)
                .frame(height: 170)
                .accessibilityHidden(true)
            let parts = problem.areaParts
            Text(verbatim: "\(parts[0]) + \(parts[1]) + \(parts[2]) + \(parts[3]) = \(problem.product)")
                .bold()
        }
        .font(.callout)
        .accessibilityElement(children: .combine)
    }
}

struct AreaGrid: View {
    let problem: MultiplicationProblem

    var body: some View {
        GeometryReader { proxy in
            // Keep the small ones column readable even though it is mathematically narrow.
            let tensShare = max(min(Double(problem.aTens) / Double(problem.a), 0.78), 0.55)
            let rowShare = max(min(Double(problem.bTens) / Double(problem.b), 0.75), 0.55)
            let w1 = proxy.size.width * tensShare
            let w2 = proxy.size.width - w1
            let h1 = proxy.size.height * rowShare
            let h2 = proxy.size.height - h1
            VStack(spacing: 3) {
                HStack(spacing: 3) {
                    cell(problem.aTens, problem.bTens, opacity: 1).frame(width: w1 - 1.5, height: h1 - 1.5)
                    cell(problem.aOnes, problem.bTens, opacity: 0.7).frame(width: w2 - 1.5, height: h1 - 1.5)
                }
                HStack(spacing: 3) {
                    cell(problem.aTens, problem.bOnes, opacity: 0.7).frame(width: w1 - 1.5, height: h2 - 1.5)
                    cell(problem.aOnes, problem.bOnes, opacity: 0.45).frame(width: w2 - 1.5, height: h2 - 1.5)
                }
            }
        }
    }

    private func cell(_ width: Int, _ height: Int, opacity: Double) -> some View {
        RoundedRectangle(cornerRadius: 6)
            .fill(Color.gmcBlue.opacity(opacity))
            .overlay {
                VStack(spacing: 2) {
                    Text(verbatim: "\(width) × \(height)")
                        .font(.caption2)
                    Text(verbatim: "\(width * height)")
                        .font(.caption.bold())
                }
                .foregroundStyle(.white)
                .minimumScaleFactor(0.5)
                .padding(2)
            }
    }
}
