import Foundation

/// A two-digit multiplication such as 24 × 15, explained with three methods.
struct MultiplicationProblem: Equatable {
    let a: Int
    let b: Int

    var product: Int { a * b }
    var aTens: Int { a - a % 10 }
    var aOnes: Int { a % 10 }
    var bTens: Int { b - b % 10 }
    var bOnes: Int { b % 10 }

    /// Singapore bar model: `b` units of `a`, grouped into tens and ones.
    var tensGroupTotal: Int { a * bTens }
    var onesGroupTotal: Int { a * bOnes }

    /// US area grid: the four partial products of (aTens + aOnes) × (bTens + bOnes).
    var areaParts: [Int] {
        [aTens * bTens, aTens * bOnes, aOnes * bTens, aOnes * bOnes]
    }

    /// Chinese "halve and double" shortcut, available when `a` is even.
    var halveAndDouble: (Int, Int)? {
        a.isMultiple(of: 2) ? (a / 2, b * 2) : nil
    }

    static let featured = MultiplicationProblem(a: 24, b: 15)

    static func random() -> MultiplicationProblem {
        var generator = SystemRandomNumberGenerator()
        return random(using: &generator)
    }

    /// Both numbers have a non-zero tens and ones digit so every method has all its parts.
    static func random<G: RandomNumberGenerator>(using generator: inout G) -> MultiplicationProblem {
        let a = [Int](12...49).filter { $0 % 10 != 0 }.randomElement(using: &generator)!
        let b = [Int](11...19).randomElement(using: &generator)!
        return MultiplicationProblem(a: a, b: b)
    }
}

/// A fraction division such as 3/4 ÷ 1/8: how many unit pieces fit in the target fraction.
struct FractionDivisionProblem: Equatable {
    let numerator: Int
    let denominator: Int
    let unitDenominator: Int

    /// How many 1/unitDenominator pieces make numerator/denominator.
    var answer: Int { numerator * unitDenominator / denominator }

    /// The factor that turns the denominator into the unit denominator.
    var scale: Int { unitDenominator / denominator }

    static let featured = FractionDivisionProblem(numerator: 3, denominator: 4, unitDenominator: 8)

    static func random() -> FractionDivisionProblem {
        var generator = SystemRandomNumberGenerator()
        return random(using: &generator)
    }

    static func random<G: RandomNumberGenerator>(using generator: inout G) -> FractionDivisionProblem {
        let unit = [4, 6, 8, 10, 12].randomElement(using: &generator)!
        let denominators = (2...unit).filter { unit.isMultiple(of: $0) }
        let denominator = denominators.randomElement(using: &generator)!
        let numerator = Int.random(in: 1..<denominator, using: &generator)
        return FractionDivisionProblem(numerator: numerator, denominator: denominator, unitDenominator: unit)
    }
}

struct QuizQuestion: Identifiable, Equatable {
    let id = UUID()
    let prompt: String
    let answer: Int
    let hint: String
    let skill: Skill
}

/// Builds the practice and relay rounds. Prompts are localized when they are created.
enum QuestionFactory {
    static func multiplicationPractice(count: Int = 5) -> [QuizQuestion] {
        (0..<count).map { _ in
            let p = MultiplicationProblem.random()
            return QuizQuestion(
                prompt: String(localized: "What is \(p.a) × \(p.b)?"),
                answer: p.product,
                hint: String(localized: "Split \(p.b) into \(p.bTens) + \(p.bOnes), multiply each part by \(p.a), then add."),
                skill: .numberSense
            )
        }
    }

    static func fractionPractice(count: Int = 5) -> [QuizQuestion] {
        (0..<count).map { _ in
            let f = FractionDivisionProblem.random()
            return QuizQuestion(
                prompt: String(localized: "How many 1/\(f.unitDenominator) pieces fit in \(f.numerator)/\(f.denominator)?"),
                answer: f.answer,
                hint: String(localized: "Multiply the top and bottom of \(f.numerator)/\(f.denominator) by \(f.scale), then count the pieces."),
                skill: .fractions
            )
        }
    }

    static func numberSenseRound(count: Int = 5) -> [QuizQuestion] {
        (0..<count).map { index in
            switch index % 4 {
            case 0:
                let a = [Int](13...39).filter { $0 % 10 != 0 }.randomElement()!
                let b = Int.random(in: 3...9)
                return QuizQuestion(
                    prompt: String(localized: "What is \(a) × \(b)?"),
                    answer: a * b,
                    hint: String(localized: "Split \(a) into \(a - a % 10) + \(a % 10), multiply each part by \(b), then add."),
                    skill: .numberSense
                )
            case 1:
                let x = Int.random(in: 11...89)
                return QuizQuestion(
                    prompt: String(localized: "What do you add to \(x) to make 100?"),
                    answer: 100 - x,
                    hint: String(localized: "Count up to the next ten, then on to 100."),
                    skill: .numberSense
                )
            case 2:
                let a = 4 * Int.random(in: 2...12)
                return QuizQuestion(
                    prompt: String(localized: "What is \(a) × 25?"),
                    answer: a * 25,
                    hint: String(localized: "25 is 100 ÷ 4: divide \(a) by 4, then multiply by 100."),
                    skill: .numberSense
                )
            default:
                let x = Int.random(in: 120...480)
                let y = Int.random(in: 96...99)
                return QuizQuestion(
                    prompt: String(localized: "What is \(x) + \(y)?"),
                    answer: x + y,
                    hint: String(localized: "Add 100, then take away \(100 - y)."),
                    skill: .numberSense
                )
            }
        }
    }

    static func barModelingRound(count: Int = 5) -> [QuizQuestion] {
        (0..<count).map { index in
            switch index % 3 {
            case 0:
                let k = Int.random(in: 2...5)
                let unit = Int.random(in: 4...15)
                let total = unit * (k + 1)
                return QuizQuestion(
                    prompt: String(localized: "Mia has \(k) times as many stickers as Leo. Together they have \(total). How many stickers does Leo have?"),
                    answer: unit,
                    hint: String(localized: "Draw 1 unit for Leo and \(k) units for Mia. That is \(k + 1) equal units in all."),
                    skill: .barModeling
                )
            case 1:
                let parts = Int.random(in: 5...9)
                let used = Int.random(in: 2..<parts)
                let unit = Int.random(in: 3...12)
                return QuizQuestion(
                    prompt: String(localized: "A ribbon is cut into \(parts) equal pieces. \(used) pieces measure \(used * unit) cm. How long was the whole ribbon, in cm?"),
                    answer: parts * unit,
                    hint: String(localized: "Find 1 unit first: \(used * unit) ÷ \(used)."),
                    skill: .barModeling
                )
            default:
                let q = [3, 4, 5, 6].randomElement()!
                let p = Int.random(in: 1..<q)
                let students = q * Int.random(in: 4...8)
                return QuizQuestion(
                    prompt: String(localized: "\(p)/\(q) of the \(students) students in a class walk to school. How many students walk?"),
                    answer: students / q * p,
                    hint: String(localized: "Split \(students) into \(q) equal units, then take \(p) of them."),
                    skill: .barModeling
                )
            }
        }
    }

    static func olympiadRound(count: Int = 5) -> [QuizQuestion] {
        (0..<count).map { index in
            switch index % 3 {
            case 0:
                let n = Int.random(in: 8...30)
                return QuizQuestion(
                    prompt: String(localized: "What is 1 + 2 + 3 + … + \(n)?"),
                    answer: n * (n + 1) / 2,
                    hint: String(localized: "Pair the first and last numbers. Each pair adds up to \(n + 1)."),
                    skill: .olympiad
                )
            case 1:
                let start = Int.random(in: 1...4)
                let terms = (start..<(start + 4)).map { $0 * ($0 + 1) }
                let next = (start + 4) * (start + 5)
                let sequence = terms.map(String.init).joined(separator: ", ")
                return QuizQuestion(
                    prompt: String(localized: "What number comes next: \(sequence), …?"),
                    answer: next,
                    hint: String(localized: "Look at the gaps between the numbers. How do they grow?"),
                    skill: .olympiad
                )
            default:
                let n = Int.random(in: 2...5)
                return QuizQuestion(
                    prompt: String(localized: "How many squares of all sizes are on a \(n) by \(n) grid?"),
                    answer: (1...n).reduce(0) { $0 + $1 * $1 },
                    hint: String(localized: "Count the 1 by 1 squares, then the 2 by 2 squares, and so on."),
                    skill: .olympiad
                )
            }
        }
    }
}
