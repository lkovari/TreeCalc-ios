import XCTest
@testable import TreeCalc

final class YardStepsTests: XCTestCase {
    func testNinePlusSevenTimesSixIsEightBeats() {
        let steps = InfixToPostfix.steps(ninePlusSevenTimesSix)
        XCTAssertEqual(steps.count, 8)
        XCTAssertEqual(steps[0].output, ["9"])
        XCTAssertTrue(steps[0].stack.isEmpty)
        XCTAssertEqual(steps[0].focus, 0)
        XCTAssertEqual(steps[0].sentence, .numberToOutput(first: true))
        XCTAssertEqual(steps[0].motion, .toOutput)
        XCTAssertEqual(steps[1].output, ["9"])
        XCTAssertEqual(steps[1].stack, [YardPlate(symbol: "+", precedence: nil)])
        XCTAssertEqual(steps[1].sentence, .pushOntoEmpty)
        XCTAssertEqual(steps[2].output, ["9", "7"])
        XCTAssertEqual(steps[2].sentence, .numberToOutput(first: false))
        XCTAssertEqual(
            steps[3].sentence,
            .compareStay(waiting: "+", waitingPrecedence: 11, incoming: "×", incomingPrecedence: 12, strict: false)
        )
        XCTAssertEqual(steps[3].focus, 3)
        XCTAssertEqual(steps[3].focusPrecedence, 12)
        XCTAssertEqual(steps[3].stack, [YardPlate(symbol: "+", precedence: 11)])
        XCTAssertEqual(steps[3].motion, .none)
        XCTAssertEqual(steps[4].sentence, .pushOnTop("×"))
        XCTAssertEqual(
            steps[4].stack,
            [YardPlate(symbol: "+", precedence: nil), YardPlate(symbol: "×", precedence: 12)]
        )
        XCTAssertNil(steps[4].focusPrecedence)
        XCTAssertEqual(steps[4].motion, .toStack)
        XCTAssertEqual(steps[5].output, ["9", "7", "6"])
        XCTAssertEqual(steps[6].incoming, .end)
        XCTAssertEqual(steps[6].sentence, .drainTopFirst)
        XCTAssertEqual(steps[6].output, ["9", "7", "6", "×"])
        XCTAssertEqual(steps[6].stack, [YardPlate(symbol: "+", precedence: nil)])
        XCTAssertEqual(steps[7].sentence, .writeOut(symbol: "+", also: true))
        XCTAssertEqual(steps[7].output, ["9", "7", "6", "×", "+"])
        XCTAssertTrue(steps[7].stack.isEmpty)
        XCTAssertEqual(steps[7].incoming, .end)
        XCTAssertEqual(
            yardSentenceText(steps[3].sentence, hungarian: false),
            "The precedence of + is 11, and of × is 12. 11 does not reach 12, so + stays."
        )
        XCTAssertEqual(
            yardSentenceText(steps[1].sentence, hungarian: true),
            "Üres veremre kerül."
        )
    }

    func testParenthesisWallIsNotCompared() {
        let steps = InfixToPostfix.steps([
            .numberLiteral("1"),
            .operatorToken(.mul),
            .leftParen,
            .numberLiteral("2"),
            .operatorToken(.add),
            .numberLiteral("3"),
            .rightParen
        ])
        let plus = steps.filter { $0.focus == 4 }
        XCTAssertFalse(plus.contains { step in
            if case .compareStay = step.sentence { return true }
            if case .comparePop = step.sentence { return true }
            return false
        })
        let landing = plus.first { step in
            if case .pushOnTop = step.sentence { return true }
            return false
        }
        XCTAssertEqual(
            landing?.stack,
            [YardPlate(symbol: "×", precedence: nil), YardPlate(symbol: "(", precedence: nil), YardPlate(symbol: "+", precedence: nil)]
        )
    }

    func testPowerStaysStacked() {
        let steps = InfixToPostfix.steps([
            .numberLiteral("2"),
            .operatorToken(.pow),
            .numberLiteral("3"),
            .operatorToken(.pow),
            .numberLiteral("2")
        ])
        let stay = steps.first { step in
            if case .compareStay = step.sentence { return true }
            return false
        }
        XCTAssertEqual(
            stay?.sentence,
            .compareStay(waiting: "^", waitingPrecedence: 99, incoming: "^", incomingPrecedence: 99, strict: true)
        )
        XCTAssertEqual(steps.last?.output, ["2", "3", "2", "^", "^"])
    }

    func testParenthesesNeverReachTheOutput() {
        let grouped = InfixToPostfix.steps([
            .leftParen,
            .numberLiteral("1"),
            .operatorToken(.add),
            .numberLiteral("2"),
            .rightParen,
            .operatorToken(.mul),
            .numberLiteral("3")
        ])
        XCTAssertFalse(grouped.contains { $0.output.contains("(") || $0.output.contains(")") })
        XCTAssertEqual(grouped.last?.output, ["1", "2", "+", "3", "×"])
        XCTAssertTrue(grouped.contains { step in
            if case .parenthesesVanish = step.sentence { return true }
            return false
        })
        let wrapped = InfixToPostfix.steps([
            .leftParen,
            .numberLiteral("1"),
            .rightParen
        ])
        XCTAssertEqual(wrapped.last?.output, ["1"])
        XCTAssertEqual(wrapped.last?.sentence, .parenthesesVanish)
    }

    func testUnbalancedParenthesesHaveNoSteps() {
        XCTAssertTrue(InfixToPostfix.steps([.numberLiteral("1"), .rightParen]).isEmpty)
        XCTAssertTrue(InfixToPostfix.steps([.leftParen, .numberLiteral("1")]).isEmpty)
        XCTAssertTrue(InfixToPostfix.steps([]).isEmpty)
        XCTAssertThrowsError(try InfixToPostfix.convert([.numberLiteral("1"), .rightParen]))
        XCTAssertEqual(try InfixToPostfix.convert([]), [])
    }

    func testLastOutputMatchesConvert() throws {
        let samples: [[Token]] = [
            ninePlusSevenTimesSix,
            [
                .leftParen, .numberLiteral("1"), .operatorToken(.add), .numberLiteral("2"), .rightParen,
                .operatorToken(.mul), .numberLiteral("3")
            ],
            [
                .numberLiteral("2"), .operatorToken(.pow), .numberLiteral("3"), .operatorToken(.pow), .numberLiteral("2")
            ],
            [
                .operatorToken(.neg), .numberLiteral("5"), .operatorToken(.pow), .numberLiteral("2")
            ],
            [
                .numberLiteral("1"), .operatorToken(.or), .numberLiteral("2"), .operatorToken(.and), .numberLiteral("3")
            ]
        ]
        for sample in samples {
            let converted = try InfixToPostfix.convert(sample).map(symbol)
            let steps = InfixToPostfix.steps(sample)
            XCTAssertEqual(steps.last?.output ?? [], converted)
        }
    }

    func testPrecedenceOnlyOnCompareAndLanding() {
        let steps = InfixToPostfix.steps(ninePlusSevenTimesSix)
        let marked = steps.enumerated().compactMap { offset, step -> Int? in
            let plate = step.stack.contains { $0.precedence != nil }
            if step.focusPrecedence != nil || plate {
                return offset
            }
            return nil
        }
        XCTAssertEqual(marked, [3, 4])
        XCTAssertEqual(steps[3].stack.compactMap(\.precedence), [11])
        XCTAssertEqual(steps[3].focusPrecedence, 12)
        XCTAssertEqual(steps[4].stack.compactMap(\.precedence), [12])
        XCTAssertNil(steps[4].focusPrecedence)
    }

    func testEnginePublishesTheWalkAndRewritesNumbers() {
        let engine = CalculatorEngine()
        pressAll(engine, "9+7*6")
        engine.press(.equals)
        let result = engine.snapshot()
        XCTAssertEqual(result.yardSteps.count, 8)
        XCTAssertEqual(result.yardSteps.last?.output, result.postfixTokens)
        engine.setBase(.hexadecimal)
        let hex = engine.snapshot()
        XCTAssertEqual(hex.yardSteps.last?.output, hex.postfixTokens)
        XCTAssertEqual(hex.postfix, "9, 7, 6, ×, +")
        let tens = CalculatorEngine()
        pressAll(tens, "10+10")
        tens.press(.equals)
        tens.setBase(.hexadecimal)
        let converted = tens.snapshot()
        XCTAssertEqual(converted.expression, "A + A")
        XCTAssertEqual(converted.postfix, "A, A, +")
        XCTAssertEqual(converted.yardSteps.first?.formula, "A + A")
        XCTAssertEqual(converted.yardSteps.last?.output, ["A", "A", "+"])
    }

    private var ninePlusSevenTimesSix: [Token] {
        [
            .numberLiteral("9"),
            .operatorToken(.add),
            .numberLiteral("7"),
            .operatorToken(.mul),
            .numberLiteral("6")
        ]
    }

    private func symbol(_ token: Token) -> String {
        switch token {
        case .numberLiteral(let raw):
            return raw
        case .operatorToken(let kind):
            return kind.displaySymbol
        case .leftParen:
            return "("
        case .rightParen:
            return ")"
        }
    }
}
