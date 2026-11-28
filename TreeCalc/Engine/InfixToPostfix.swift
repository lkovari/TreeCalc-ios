import Foundation

enum InfixToPostfix {
    static func convert(_ infix: [Token]) throws -> [Token] {
        try walk(infix).tokens
    }

    static func steps(_ infix: [Token]) -> [YardStep] {
        (try? walk(infix).steps) ?? []
    }

    static func sourceIndices(_ infix: [Token]) -> [Int] {
        var output: [Int] = []
        var operators: [YardMark] = []
        for (index, token) in infix.enumerated() {
            switch token {
            case .numberLiteral:
                output.append(index)
            case .operatorToken(let kind):
                while let top = operators.last {
                    if case .operatorIndex(let stackedIndex) = top,
                       case .operatorToken(let stacked) = infix[stackedIndex],
                       shouldPop(incoming: kind, stackTop: stacked) {
                        operators.removeLast()
                        output.append(stackedIndex)
                    } else {
                        break
                    }
                }
                operators.append(.operatorIndex(index))
            case .leftParen:
                operators.append(.paren)
            case .rightParen:
                var foundLeft = false
                while !operators.isEmpty {
                    let top = operators.removeLast()
                    if case .paren = top {
                        foundLeft = true
                        break
                    }
                    if case .operatorIndex(let stackedIndex) = top {
                        output.append(stackedIndex)
                    }
                }
                if !foundLeft {
                    return []
                }
            }
        }
        while !operators.isEmpty {
            let top = operators.removeLast()
            if case .paren = top {
                return []
            }
            if case .operatorIndex(let stackedIndex) = top {
                output.append(stackedIndex)
            }
        }
        return output
    }

    private enum YardMark {
        case operatorIndex(Int)
        case paren
    }

    private static func shouldPop(incoming: OperatorKind, stackTop: OperatorKind) -> Bool {
        if incoming.associativity == .right {
            return stackTop.precedence > incoming.precedence
        }
        return stackTop.precedence >= incoming.precedence
    }

    private static func walk(_ infix: [Token]) throws -> (tokens: [Token], steps: [YardStep]) {
        let formula = infix.map(tokenSymbol).joined(separator: " ")
        var outputTokens: [Token] = []
        var outputSymbols: [String] = []
        var stack: [StackMark] = []
        var steps: [YardStep] = []
        var seenNumber = false

        func plates(topPrecedence: Int?) -> [YardPlate] {
            stack.enumerated().map { index, mark in
                let symbol: String
                switch mark {
                case .op(let token):
                    symbol = tokenSymbol(token)
                case .wall:
                    symbol = "("
                }
                let precedence = index == stack.count - 1 ? topPrecedence : nil
                return YardPlate(symbol: symbol, precedence: precedence)
            }
        }

        func emit(
            focus: Int?,
            focusPrecedence: Int?,
            topPrecedence: Int?,
            sentence: YardSentence,
            motion: YardMotion,
            incoming: YardIncoming = .formula
        ) {
            steps.append(
                YardStep(
                    formula: formula,
                    incoming: incoming,
                    focus: focus,
                    focusPrecedence: focusPrecedence,
                    stack: plates(topPrecedence: topPrecedence),
                    output: outputSymbols,
                    sentence: sentence,
                    motion: motion
                )
            )
        }

        for (index, token) in infix.enumerated() {
            switch token {
            case .numberLiteral:
                outputTokens.append(token)
                outputSymbols.append(tokenSymbol(token))
                let first = !seenNumber
                seenNumber = true
                emit(
                    focus: index,
                    focusPrecedence: nil,
                    topPrecedence: nil,
                    sentence: .numberToOutput(first: first),
                    motion: .toOutput
                )
            case .leftParen:
                stack.append(.wall)
                emit(
                    focus: index,
                    focusPrecedence: nil,
                    topPrecedence: nil,
                    sentence: .leftParenWall,
                    motion: .toStack
                )
            case .rightParen:
                var firstPull = true
                while let top = stack.last {
                    guard case .op(let stacked) = top else { break }
                    stack.removeLast()
                    outputTokens.append(stacked)
                    let symbol = tokenSymbol(stacked)
                    outputSymbols.append(symbol)
                    emit(
                        focus: index,
                        focusPrecedence: nil,
                        topPrecedence: nil,
                        sentence: .pullToWall(symbol: symbol, first: firstPull),
                        motion: .toOutput
                    )
                    firstPull = false
                }
                guard case .wall = stack.last else {
                    throw CalculatorException(kind: .unbalancedParentheses)
                }
                stack.removeLast()
                emit(
                    focus: index,
                    focusPrecedence: nil,
                    topPrecedence: nil,
                    sentence: .parenthesesVanish,
                    motion: .vanish
                )
            case .operatorToken(let kind):
                var compared = false
                let strict = kind.associativity == .right
                while let top = stack.last {
                    guard case .op(let stacked) = top, case .operatorToken(let stackedKind) = stacked else {
                        break
                    }
                    compared = true
                    if shouldPop(incoming: kind, stackTop: stackedKind) {
                        emit(
                            focus: index,
                            focusPrecedence: kind.precedence,
                            topPrecedence: stackedKind.precedence,
                            sentence: .comparePop(
                                waiting: stackedKind.displaySymbol,
                                waitingPrecedence: stackedKind.precedence,
                                incoming: kind.displaySymbol,
                                incomingPrecedence: kind.precedence,
                                strict: strict
                            ),
                            motion: .none
                        )
                        stack.removeLast()
                        outputTokens.append(stacked)
                        outputSymbols.append(stackedKind.displaySymbol)
                        emit(
                            focus: index,
                            focusPrecedence: nil,
                            topPrecedence: nil,
                            sentence: .writeOut(symbol: stackedKind.displaySymbol, also: false),
                            motion: .toOutput
                        )
                    } else {
                        emit(
                            focus: index,
                            focusPrecedence: kind.precedence,
                            topPrecedence: stackedKind.precedence,
                            sentence: .compareStay(
                                waiting: stackedKind.displaySymbol,
                                waitingPrecedence: stackedKind.precedence,
                                incoming: kind.displaySymbol,
                                incomingPrecedence: kind.precedence,
                                strict: strict
                            ),
                            motion: .none
                        )
                        break
                    }
                }
                stack.append(.op(token))
                if compared {
                    emit(
                        focus: index,
                        focusPrecedence: nil,
                        topPrecedence: kind.precedence,
                        sentence: .pushOnTop(kind.displaySymbol),
                        motion: .toStack
                    )
                } else if stack.count == 1 {
                    emit(
                        focus: index,
                        focusPrecedence: nil,
                        topPrecedence: nil,
                        sentence: .pushOntoEmpty,
                        motion: .toStack
                    )
                } else {
                    emit(
                        focus: index,
                        focusPrecedence: nil,
                        topPrecedence: nil,
                        sentence: .pushOnTop(kind.displaySymbol),
                        motion: .toStack
                    )
                }
            }
        }

        var drained = false
        while !stack.isEmpty {
            switch stack.removeLast() {
            case .wall:
                throw CalculatorException(kind: .unbalancedParentheses)
            case .op(let token):
                guard case .operatorToken(let kind) = token else {
                    throw CalculatorException(kind: .malformedExpression)
                }
                outputTokens.append(token)
                outputSymbols.append(kind.displaySymbol)
                let sentence: YardSentence = drained
                    ? .writeOut(symbol: kind.displaySymbol, also: true)
                    : .drainTopFirst
                drained = true
                emit(
                    focus: nil,
                    focusPrecedence: nil,
                    topPrecedence: nil,
                    sentence: sentence,
                    motion: .toOutput,
                    incoming: .end
                )
            }
        }
        return (outputTokens, steps)
    }

    private static func tokenSymbol(_ token: Token) -> String {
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

    private enum StackMark {
        case op(Token)
        case wall
    }
}
