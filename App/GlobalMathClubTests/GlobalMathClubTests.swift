import XCTest
@testable import GlobalMathClub

final class MathProblemTests: XCTestCase {
    func testFeaturedMultiplicationMatchesScreenshot() {
        let problem = MultiplicationProblem.featured
        XCTAssertEqual(problem.product, 360)
        XCTAssertEqual(problem.tensGroupTotal, 240)
        XCTAssertEqual(problem.onesGroupTotal, 120)
        XCTAssertEqual(problem.areaParts, [200, 100, 40, 20])
    }

    func testEveryMethodAddsUpToTheProduct() {
        for _ in 0..<500 {
            let p = MultiplicationProblem.random()
            XCTAssertNotEqual(p.aOnes, 0)
            XCTAssertNotEqual(p.bOnes, 0)
            XCTAssertEqual(p.tensGroupTotal + p.onesGroupTotal, p.product)
            XCTAssertEqual(p.areaParts.reduce(0, +), p.product)
            if let (x, y) = p.halveAndDouble {
                XCTAssertEqual(x * y, p.product)
            }
        }
    }

    func testFeaturedFractionMatchesScreenshot() {
        XCTAssertEqual(FractionDivisionProblem.featured.answer, 6)
    }

    func testFractionDivisionAlwaysGivesWholePieces() {
        for _ in 0..<500 {
            let f = FractionDivisionProblem.random()
            XCTAssertTrue(f.unitDenominator.isMultiple(of: f.denominator))
            XCTAssertLessThan(f.numerator, f.denominator)
            XCTAssertEqual(f.answer * f.denominator, f.numerator * f.unitDenominator)
            XCTAssertLessThanOrEqual(f.answer, f.unitDenominator)
        }
    }

    func testRoundsHaveTheRequestedLengthAndPositiveAnswers() {
        let rounds = [
            QuestionFactory.numberSenseRound(count: 8),
            QuestionFactory.barModelingRound(count: 8),
            QuestionFactory.olympiadRound(count: 8),
            QuestionFactory.multiplicationPractice(count: 8),
            QuestionFactory.fractionPractice(count: 8),
        ]
        for round in rounds {
            XCTAssertEqual(round.count, 8)
            for question in round {
                XCTAssertGreaterThan(question.answer, 0)
                XCTAssertFalse(question.prompt.isEmpty)
                XCTAssertFalse(question.hint.isEmpty)
            }
        }
    }
}

final class AppStateTests: XCTestCase {
    private var defaults: UserDefaults!
    private let suite = "GlobalMathClubTests"

    override func setUp() {
        super.setUp()
        defaults = UserDefaults(suiteName: suite)
        defaults.removePersistentDomain(forName: suite)
    }

    override func tearDown() {
        defaults.removePersistentDomain(forName: suite)
        super.tearDown()
    }

    func testProgressIsSavedAndReloaded() {
        let state = AppState(defaults: defaults)
        state.record(.fractions, correct: true)
        state.record(.fractions, correct: false)
        state.joinClub(nickname: " Fox ", classCode: "gmc2026", avatar: "🦊")

        let reloaded = AppState(defaults: defaults)
        XCTAssertEqual(reloaded.record(for: .fractions), SkillRecord(attempts: 2, correct: 1))
        XCTAssertEqual(reloaded.student?.nickname, "Fox")
        XCTAssertEqual(reloaded.student?.classCode, "GMC2026")
        XCTAssertEqual(reloaded.conceptualMastery, 0.5, accuracy: 0.0001)
    }

    func testDeleteAllDataRemovesEverything() {
        let state = AppState(defaults: defaults)
        state.record(.olympiad, correct: true)
        state.createClub(name: "Maple Elementary")
        state.deleteAllData()

        XCTAssertNil(state.club)
        XCTAssertEqual(state.totalAttempts, 0)
        XCTAssertNil(AppState(defaults: defaults).club)
    }

    func testClassCodes() {
        XCTAssertTrue(AppState.isValidClassCode("GMC2026"))
        XCTAssertFalse(AppState.isValidClassCode("ab"))
        XCTAssertFalse(AppState.isValidClassCode("GMC-26"))
        let code = AppState.makeClassCode()
        XCTAssertEqual(code.count, 6)
        XCTAssertTrue(AppState.isValidClassCode(code))
    }

    func testRelayWeekAndStreak() {
        let state = AppState(defaults: defaults)
        let monday = DateComponents(calendar: Calendar(identifier: .iso8601), year: 2026, month: 12, day: 21).date!
        for round in 1...AppState.relayRounds {
            state.completeRelayRound(round, score: 5, now: monday)
        }
        XCTAssertEqual(state.weeklyParticipation(now: monday), 1)
        XCTAssertEqual(state.shields, 15)
        XCTAssertEqual(state.weekStreak, 1)

        // Replaying a round keeps the best score and does not add shields again.
        state.completeRelayRound(1, score: 2, now: monday)
        XCTAssertEqual(state.relayScore(round: 1, now: monday), 5)
        XCTAssertEqual(state.shields, 15)

        let nextWeek = Calendar(identifier: .iso8601).date(byAdding: .day, value: 7, to: monday)!
        XCTAssertEqual(state.weeklyParticipation(now: nextWeek), 0)
        for round in 1...AppState.relayRounds {
            state.completeRelayRound(round, score: 4, now: nextWeek)
        }
        XCTAssertEqual(state.weekStreak, 2)
    }

    func testFreePracticeLimitResetsDaily() {
        let state = AppState(defaults: defaults)
        let day = Date(timeIntervalSince1970: 1_800_000_000)
        for _ in 0..<AppState.freeDailyLimit {
            state.usePractice(now: day)
        }
        XCTAssertEqual(state.freePracticeRemaining(now: day), 0)
        XCTAssertEqual(state.freePracticeRemaining(now: day.addingTimeInterval(86_400 * 2)), AppState.freeDailyLimit)
    }
}
