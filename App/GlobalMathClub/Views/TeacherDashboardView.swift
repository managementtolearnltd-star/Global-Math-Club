import SwiftUI

/// Screenshot 4: "Zero-Prep Teacher Toolkit". Sits behind the parental gate.
struct TeacherDashboardView: View {
    @Environment(AppState.self) private var appState
    @State private var clubName = ""
    @State private var studentName = ""
    @State private var certificate: Image?
    @State private var confirmClose = false

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 20) {
                    HeroHeader(
                        badgeColor: .gmcPurple,
                        title: "Zero-Prep Teacher Toolkit",
                        subtitle: "Launch a 45-min school club in 2 mins"
                    )
                    if let club = appState.club {
                        clubCard(club)
                    } else {
                        createClubCard
                    }
                    trackerCard
                    sessionPlanCard
                    certificateCard
                }
                .readableColumn()
            }
            .gmcBackground()
            .navigationTitle("Teacher")
            .confirmationDialog("Close this club?", isPresented: $confirmClose, titleVisibility: .visible) {
                Button("Close club", role: .destructive) { appState.closeClub() }
            } message: {
                Text("The class code will stop working on this device.")
            }
        }
    }

    private var createClubCard: some View {
        WhiteCard {
            Text("Start your club").font(.title2.bold())
            Text("Name your club and we'll make a class code that students type in to join.")
                .font(.callout)
                .foregroundStyle(Color.gmcSubtle)
            TextField("Club name, for example Maple Elementary", text: $clubName)
                .textFieldStyle(.roundedBorder)
            Button("Create Club") {
                appState.createClub(name: clubName)
                clubName = ""
            }
            .buttonStyle(PrimaryButtonStyle(color: .gmcPurple))
            .disabled(clubName.trimmingCharacters(in: .whitespaces).isEmpty)
        }
    }

    private func clubCard(_ club: TeacherClub) -> some View {
        WhiteCard {
            Text(verbatim: club.name).font(.title2.bold())
            Text("Class code").font(.subheadline.bold()).foregroundStyle(Color.gmcSubtle)
            Text(verbatim: club.code)
                .font(.system(size: 40, weight: .heavy, design: .monospaced))
                .textSelection(.enabled)
            ShareLink(item: String(localized: "Join our Global Math Club! Open the app, tap Relays and enter class code \(club.code).")) {
                Label("Share the class code", systemImage: "square.and.arrow.up")
            }
            .buttonStyle(PrimaryButtonStyle(color: .gmcPurple))
            Button("Close club", role: .destructive) { confirmClose = true }
                .frame(maxWidth: .infinity)
        }
    }

    private var trackerCard: some View {
        WhiteCard {
            Text("Club Progress & Mastery Tracker").font(.title2.bold())
            ProgressBarRow(
                label: Text("Conceptual Mastery Rate: \(appState.conceptualMastery, format: .percent.precision(.fractionLength(0)))"),
                value: appState.conceptualMastery,
                color: .gmcGreen
            )
            ProgressBarRow(
                label: Text("Weekly Squad Participation: \(appState.weeklyParticipation(), format: .percent.precision(.fractionLength(0)))"),
                value: appState.weeklyParticipation(),
                color: .gmcPurple
            )
            ProgressBarRow(
                label: Text("Olympiad Readiness Score: \(appState.olympiadReadiness, format: .percent.precision(.fractionLength(0)))"),
                value: appState.olympiadReadiness,
                color: .gmcAmber
            )
            Divider()
            ForEach(Skill.allCases) { skill in
                let record = appState.record(for: skill)
                HStack {
                    Text(skill.title)
                    Spacer()
                    Text("\(record.correct) of \(record.attempts) correct")
                        .foregroundStyle(Color.gmcSubtle)
                }
                .font(.callout)
            }
            Text("Figures come from the practice done on this device.")
                .font(.footnote)
                .foregroundStyle(Color.gmcSubtle)
        }
    }

    private var sessionPlanCard: some View {
        WhiteCard {
            Text("45-minute club plan").font(.title2.bold())
            planRow(minutes: 10, text: "Warm-up: Squad Relay Round 1, Number Sense")
            planRow(minutes: 15, text: "Global Methods: solve one problem three ways together")
            planRow(minutes: 15, text: "Bar Modeling and Fractions practice in pairs")
            planRow(minutes: 5, text: "Club Shields, shout-outs and certificates")
        }
    }

    private func planRow(minutes: Int, text: LocalizedStringKey) -> some View {
        HStack(alignment: .top, spacing: 12) {
            Text("\(minutes) min")
                .font(.callout.bold())
                .foregroundStyle(Color.gmcPurple)
                .frame(width: 64, alignment: .leading)
            Text(text).font(.callout)
        }
    }

    private var certificateCard: some View {
        WhiteCard {
            Text("Printable certificate").font(.title2.bold())
            TextField("Student nickname", text: $studentName)
                .textFieldStyle(.roundedBorder)
            Button("Make certificate") { makeCertificate() }
                .buttonStyle(PrimaryButtonStyle(color: .gmcAmber))
                .disabled(studentName.trimmingCharacters(in: .whitespaces).isEmpty)
            if let certificate {
                certificate
                    .resizable()
                    .scaledToFit()
                    .clipShape(RoundedRectangle(cornerRadius: 8))
                ShareLink(item: certificate, preview: SharePreview("Certificate", image: certificate)) {
                    Label("Print or share", systemImage: "printer.fill")
                }
                .buttonStyle(PrimaryButtonStyle(color: .gmcPurple))
            }
        }
    }

    @MainActor
    private func makeCertificate() {
        let view = CertificateView(
            studentName: studentName.trimmingCharacters(in: .whitespaces),
            clubName: appState.club?.name,
            date: .now
        )
        let renderer = ImageRenderer(content: view)
        renderer.scale = 2
        if let image = renderer.uiImage {
            certificate = Image(uiImage: image)
        }
    }
}

struct CertificateView: View {
    let studentName: String
    let clubName: String?
    let date: Date

    var body: some View {
        VStack(spacing: 18) {
            Text(verbatim: "GLOBAL MATH CLUB")
                .font(.headline.weight(.heavy))
                .foregroundStyle(Color.gmcInk)
                .padding(.horizontal, 12)
                .padding(.vertical, 6)
                .background(Color.gmcAmber, in: RoundedRectangle(cornerRadius: 8))
            Text("Certificate of Achievement")
                .font(.system(size: 34, weight: .bold, design: .serif))
            Text("This certificate is proudly presented to")
                .font(.title3)
            Text(verbatim: studentName)
                .font(.system(size: 44, weight: .heavy, design: .rounded))
                .foregroundStyle(Color.gmcPurple)
            Text("for solving math the world's smartest ways.")
                .font(.title3)
            if let clubName {
                Text(verbatim: clubName).font(.headline)
            }
            Text(date, format: .dateTime.day().month(.wide).year())
                .font(.subheadline)
        }
        .multilineTextAlignment(.center)
        .foregroundStyle(Color.gmcInk)
        .padding(48)
        .frame(width: 842, height: 595)
        .background(Color.white)
        .overlay(RoundedRectangle(cornerRadius: 4).stroke(Color.gmcAmber, lineWidth: 14).padding(14))
        .environment(\.colorScheme, .light)
    }
}
