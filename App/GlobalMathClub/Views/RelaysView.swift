import SwiftUI

/// Screenshot 3: "Team Up in School Relays".
struct RelaysView: View {
    @Environment(AppState.self) private var appState

    var body: some View {
        NavigationStack {
            Group {
                if let student = appState.student {
                    SquadRelayView(student: student)
                } else {
                    JoinClubView()
                }
            }
            .navigationTitle("Squad Relays")
        }
    }
}

struct JoinClubView: View {
    @Environment(AppState.self) private var appState
    @State private var classCode = ""
    @State private var nickname = ""
    @State private var avatar = JoinClubView.avatars[0]

    static let avatars = ["🦊", "🐼", "🐯", "🐙", "🦉", "🐢", "🦄", "🐝"]

    private var canJoin: Bool {
        AppState.isValidClassCode(classCode) && AppState.isValidNickname(nickname)
    }

    var body: some View {
        ScrollView {
            VStack(spacing: 20) {
                HeroHeader(
                    badgeColor: .gmcSky,
                    title: "Join a Club",
                    subtitle: "Your teacher gives you a class code. No email needed."
                )
                WhiteCard {
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Class code").font(.subheadline.bold())
                        TextField("For example GMC2026", text: $classCode)
                            .textInputAutocapitalization(.characters)
                            .autocorrectionDisabled()
                            .textFieldStyle(.roundedBorder)
                    }
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Nickname").font(.subheadline.bold())
                        TextField("Pick a fun nickname, not your real name", text: $nickname)
                            .autocorrectionDisabled()
                            .textFieldStyle(.roundedBorder)
                    }
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Avatar").font(.subheadline.bold())
                        LazyVGrid(columns: Array(repeating: GridItem(.flexible()), count: 4), spacing: 10) {
                            ForEach(Self.avatars, id: \.self) { option in
                                Button {
                                    avatar = option
                                } label: {
                                    Text(verbatim: option)
                                        .font(.largeTitle)
                                        .frame(maxWidth: .infinity, minHeight: 56)
                                        .background(
                                            RoundedRectangle(cornerRadius: 12)
                                                .fill(option == avatar ? Color.gmcSky.opacity(0.3) : Color.gmcTrack)
                                        )
                                        .overlay(
                                            RoundedRectangle(cornerRadius: 12)
                                                .stroke(option == avatar ? Color.gmcSky : .clear, lineWidth: 2)
                                        )
                                }
                                .buttonStyle(.plain)
                            }
                        }
                    }
                    Button("Join a Club") {
                        appState.joinClub(nickname: nickname, classCode: classCode, avatar: avatar)
                    }
                    .buttonStyle(PrimaryButtonStyle(color: .gmcSky))
                    .disabled(!canJoin)
                    .opacity(canJoin ? 1 : 0.5)
                }
            }
            .readableColumn()
        }
        .gmcBackground()
    }
}

struct SquadRelayView: View {
    let student: StudentProfile

    @Environment(AppState.self) private var appState
    @State private var activeRound: RelayRound?
    @State private var confirmLeave = false

    struct RelayRound: Identifiable {
        let number: Int
        var id: Int { number }
    }

    var body: some View {
        ScrollView {
            VStack(spacing: 20) {
                HeroHeader(
                    badgeColor: .gmcSky,
                    title: "Team Up in School Relays",
                    subtitle: "Solve the weekly puzzles and earn Club Shields"
                )
                WhiteCard {
                    HStack(spacing: 12) {
                        Text(verbatim: student.avatar).font(.system(size: 40))
                        VStack(alignment: .leading, spacing: 2) {
                            Text(verbatim: student.nickname).font(.title2.bold())
                            Text("Class code \(student.classCode)")
                                .font(.subheadline)
                                .foregroundStyle(Color.gmcSubtle)
                        }
                    }
                    roundRow(1, title: Text("Round 1: Number Sense"), color: .gmcGreen)
                    roundRow(2, title: Text("Round 2: Bar Modeling"), color: .gmcGreen)
                    roundRow(3, title: Text("Round 3: Olympiad Bonus"), color: .gmcSky)
                    Text("Relays reset every Monday. Tap a round to play it.")
                        .font(.footnote)
                        .foregroundStyle(Color.gmcSubtle)
                }
                HStack(spacing: 12) {
                    statTile(value: appState.shields, label: "Club Shields", systemImage: "shield.lefthalf.filled", color: .gmcAmber)
                    statTile(value: appState.weekStreak, label: "Week streak", systemImage: "flame.fill", color: .gmcRed)
                }
            }
            .readableColumn()
        }
        .gmcBackground()
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Menu {
                    Button("Leave this club", role: .destructive) { confirmLeave = true }
                } label: {
                    Image(systemName: "ellipsis.circle")
                        .accessibilityLabel(Text("More"))
                }
            }
        }
        .confirmationDialog("Leave this club?", isPresented: $confirmLeave, titleVisibility: .visible) {
            Button("Leave this club", role: .destructive) { appState.leaveClub() }
        } message: {
            Text("Your practice progress stays on this device.")
        }
        .sheet(item: $activeRound) { round in
            QuizView(
                title: "Squad Relay",
                questions: questions(for: round.number),
                tint: round.number == 3 ? .gmcSky : .gmcGreen
            ) { score in
                appState.completeRelayRound(round.number, score: score)
            }
        }
    }

    private func questions(for round: Int) -> [QuizQuestion] {
        switch round {
        case 1: QuestionFactory.numberSenseRound(count: AppState.questionsPerRound)
        case 2: QuestionFactory.barModelingRound(count: AppState.questionsPerRound)
        default: QuestionFactory.olympiadRound(count: AppState.questionsPerRound)
        }
    }

    private func roundRow(_ number: Int, title: Text, color: Color) -> some View {
        let score = appState.relayScore(round: number)
        let status: Text = if let score {
            score == AppState.questionsPerRound ? Text("Solved!") : Text("\(score) of \(AppState.questionsPerRound) correct. Tap to try again.")
        } else {
            Text("Ready to start")
        }
        return Button {
            activeRound = RelayRound(number: number)
        } label: {
            VStack(alignment: .leading, spacing: 6) {
                ProgressBarRow(
                    label: title,
                    value: Double(score ?? 0) / Double(AppState.questionsPerRound),
                    color: color
                )
                status
                    .font(.caption)
                    .foregroundStyle(Color.gmcSubtle)
            }
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }

    private func statTile(value: Int, label: LocalizedStringKey, systemImage: String, color: Color) -> some View {
        VStack(spacing: 6) {
            Image(systemName: systemImage)
                .font(.title2)
                .foregroundStyle(color)
            Text(verbatim: "\(value)")
                .font(.title.bold())
                .foregroundStyle(.white)
            Text(label)
                .font(.footnote)
                .foregroundStyle(Color.white.opacity(0.7))
        }
        .frame(maxWidth: .infinity)
        .padding(16)
        .background(Color.gmcPanel, in: RoundedRectangle(cornerRadius: 16))
        .accessibilityElement(children: .combine)
    }
}
