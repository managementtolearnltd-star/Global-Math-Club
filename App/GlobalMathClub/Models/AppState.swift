import Foundation
import Observation

enum Skill: String, Codable, CaseIterable, Identifiable {
    case numberSense
    case fractions
    case barModeling
    case olympiad

    var id: String { rawValue }

    var title: LocalizedStringResource {
        switch self {
        case .numberSense: "Number Sense"
        case .fractions: "Fractions"
        case .barModeling: "Bar Modeling"
        case .olympiad: "Olympiad"
        }
    }
}

struct SkillRecord: Codable, Equatable {
    var attempts = 0
    var correct = 0

    var accuracy: Double {
        attempts == 0 ? 0 : Double(correct) / Double(attempts)
    }
}

struct StudentProfile: Codable, Equatable {
    var nickname: String
    var classCode: String
    var avatar: String
}

struct TeacherClub: Codable, Equatable {
    var name: String
    var code: String
    var createdAt: Date
}

/// Everything the app keeps. It stays on this device, in UserDefaults.
struct SavedData: Codable, Equatable {
    var student: StudentProfile?
    var club: TeacherClub?
    var records: [String: SkillRecord] = [:]
    var relayWeek = ""
    var relayScores: [Int: Int] = [:]
    var shields = 0
    var weekStreak = 0
    var lastCompletedWeek = ""
    var freeDay = ""
    var freeUsed = 0
}

@Observable
final class AppState {
    static let freeDailyLimit = 20
    static let relayRounds = 3
    static let questionsPerRound = 5

    private(set) var data: SavedData
    private let defaults: UserDefaults
    private let storageKey = "gmc.savedData.v1"

    init(defaults: UserDefaults = .standard) {
        self.defaults = defaults
        if let raw = defaults.data(forKey: storageKey),
           let decoded = try? JSONDecoder().decode(SavedData.self, from: raw) {
            data = decoded
        } else {
            data = SavedData()
        }
    }

    private func save() {
        if let raw = try? JSONEncoder().encode(data) {
            defaults.set(raw, forKey: storageKey)
        }
    }

    // MARK: Progress

    func record(_ skill: Skill, correct: Bool) {
        var record = data.records[skill.rawValue] ?? SkillRecord()
        record.attempts += 1
        if correct { record.correct += 1 }
        data.records[skill.rawValue] = record
        save()
    }

    func record(for skill: Skill) -> SkillRecord {
        data.records[skill.rawValue] ?? SkillRecord()
    }

    var totalAttempts: Int {
        data.records.values.reduce(0) { $0 + $1.attempts }
    }

    /// Share of all answers that were right.
    var conceptualMastery: Double {
        let attempts = totalAttempts
        guard attempts > 0 else { return 0 }
        return Double(data.records.values.reduce(0) { $0 + $1.correct }) / Double(attempts)
    }

    /// Olympiad accuracy, weighted with overall mastery so it grows as the student practises.
    var olympiadReadiness: Double {
        let olympiad = record(for: .olympiad)
        guard olympiad.attempts > 0 else { return conceptualMastery * 0.5 }
        return olympiad.accuracy * 0.7 + conceptualMastery * 0.3
    }

    // MARK: Student club membership

    var student: StudentProfile? { data.student }

    static func isValidClassCode(_ code: String) -> Bool {
        let trimmed = code.trimmingCharacters(in: .whitespaces)
        return (4...8).contains(trimmed.count) && trimmed.allSatisfy { $0.isLetter || $0.isNumber }
    }

    static func isValidNickname(_ name: String) -> Bool {
        (2...16).contains(name.trimmingCharacters(in: .whitespaces).count)
    }

    func joinClub(nickname: String, classCode: String, avatar: String) {
        data.student = StudentProfile(
            nickname: nickname.trimmingCharacters(in: .whitespaces),
            classCode: classCode.trimmingCharacters(in: .whitespaces).uppercased(),
            avatar: avatar
        )
        save()
    }

    func leaveClub() {
        data.student = nil
        save()
    }

    // MARK: Teacher club

    var club: TeacherClub? { data.club }

    static func makeClassCode() -> String {
        let alphabet = Array("ABCDEFGHJKLMNPQRSTUVWXYZ23456789")
        return String((0..<6).map { _ in alphabet.randomElement()! })
    }

    func createClub(name: String, now: Date = .now) {
        data.club = TeacherClub(
            name: name.trimmingCharacters(in: .whitespaces),
            code: Self.makeClassCode(),
            createdAt: now
        )
        save()
    }

    func closeClub() {
        data.club = nil
        save()
    }

    // MARK: Weekly relays

    static func weekKey(for date: Date) -> String {
        let calendar = Calendar(identifier: .iso8601)
        let year = calendar.component(.yearForWeekOfYear, from: date)
        let week = calendar.component(.weekOfYear, from: date)
        return "\(year)-W\(week)"
    }

    private func rollWeekIfNeeded(now: Date) {
        let key = Self.weekKey(for: now)
        if data.relayWeek != key {
            data.relayWeek = key
            data.relayScores = [:]
        }
    }

    func relayScore(round: Int, now: Date = .now) -> Int? {
        data.relayWeek == Self.weekKey(for: now) ? data.relayScores[round] : nil
    }

    func completeRelayRound(_ round: Int, score: Int, now: Date = .now) {
        rollWeekIfNeeded(now: now)
        let best = max(data.relayScores[round] ?? 0, score)
        let isFirstFinish = data.relayScores[round] == nil
        data.relayScores[round] = best
        if isFirstFinish {
            data.shields += score
        }
        if data.relayScores.count == Self.relayRounds && data.lastCompletedWeek != data.relayWeek {
            let calendar = Calendar(identifier: .iso8601)
            let lastWeek = calendar.date(byAdding: .weekOfYear, value: -1, to: now).map(Self.weekKey(for:))
            data.weekStreak = data.lastCompletedWeek == lastWeek ? data.weekStreak + 1 : 1
            data.lastCompletedWeek = data.relayWeek
        }
        save()
    }

    func weeklyParticipation(now: Date = .now) -> Double {
        guard data.relayWeek == Self.weekKey(for: now) else { return 0 }
        return Double(data.relayScores.count) / Double(Self.relayRounds)
    }

    var shields: Int { data.shields }
    var weekStreak: Int { data.weekStreak }

    // MARK: Free daily practice

    private static func dayKey(for date: Date) -> String {
        let parts = Calendar.current.dateComponents([.year, .month, .day], from: date)
        return "\(parts.year ?? 0)-\(parts.month ?? 0)-\(parts.day ?? 0)"
    }

    func freePracticeRemaining(now: Date = .now) -> Int {
        guard data.freeDay == Self.dayKey(for: now) else { return Self.freeDailyLimit }
        return max(Self.freeDailyLimit - data.freeUsed, 0)
    }

    func usePractice(now: Date = .now) {
        let key = Self.dayKey(for: now)
        if data.freeDay != key {
            data.freeDay = key
            data.freeUsed = 0
        }
        data.freeUsed += 1
        save()
    }

    // MARK: Account deletion

    /// Removes every piece of data the app has stored (App Store Guideline 5.1.1(v)).
    func deleteAllData() {
        data = SavedData()
        defaults.removeObject(forKey: storageKey)
    }
}
