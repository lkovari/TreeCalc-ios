import Foundation

struct YardPlate: Equatable {
    var symbol: String
    var precedence: Int?
}

enum YardIncoming: Equatable {
    case formula
    case end
}

enum YardMotion: Equatable {
    case none
    case toStack
    case toOutput
    case vanish
}

enum YardSentence: Equatable {
    case numberToOutput(first: Bool)
    case pushOntoEmpty
    case pushOnTop(String)
    case compareStay(waiting: String, waitingPrecedence: Int, incoming: String, incomingPrecedence: Int, strict: Bool)
    case comparePop(waiting: String, waitingPrecedence: Int, incoming: String, incomingPrecedence: Int, strict: Bool)
    case writeOut(symbol: String, also: Bool)
    case drainTopFirst
    case leftParenWall
    case pullToWall(symbol: String, first: Bool)
    case parenthesesVanish
}

struct YardStep: Equatable {
    var formula: String
    var incoming: YardIncoming
    var focus: Int?
    var focusPrecedence: Int?
    var stack: [YardPlate]
    var output: [String]
    var sentence: YardSentence
    var motion: YardMotion
}

func precedenceSubscript(_ value: Int) -> String {
    let digits = Array("₀₁₂₃₄₅₆₇₈₉")
    return String(String(value).compactMap { character in
        guard let number = character.wholeNumberValue, digits.indices.contains(number) else { return nil }
        return digits[number]
    })
}

func yardSentenceText(_ sentence: YardSentence, hungarian: Bool) -> String {
    switch sentence {
    case .numberToOutput(let first):
        if first {
            return hungarian ? "A szám azonnal a kimenetre kerül." : "The number goes straight to the output."
        }
        return hungarian ? "A szám a kimenetre kerül." : "The number goes to the output."
    case .pushOntoEmpty:
        return hungarian ? "Üres veremre kerül." : "It goes onto an empty stack."
    case .pushOnTop(let symbol):
        return hungarian ? "A \(symbol) a tetejére kerül." : "\(symbol) goes on top."
    case .compareStay(let waiting, let waitingPrecedence, let incoming, let incomingPrecedence, let strict):
        if hungarian {
            if strict {
                return "A \(waiting) precedenciája \(waitingPrecedence), a \(incoming)-é \(incomingPrecedence). A \(waitingPrecedence) nem nagyobb a \(incomingPrecedence)-nél, ezért a \(waiting) marad."
            }
            return "A \(waiting) precedenciája \(waitingPrecedence), a \(incoming)-é \(incomingPrecedence). A \(waitingPrecedence) nem éri el a \(incomingPrecedence)-t, ezért a \(waiting) marad."
        }
        if strict {
            return "The precedence of \(waiting) is \(waitingPrecedence), and of \(incoming) is \(incomingPrecedence). \(waitingPrecedence) is not greater than \(incomingPrecedence), so \(waiting) stays."
        }
        return "The precedence of \(waiting) is \(waitingPrecedence), and of \(incoming) is \(incomingPrecedence). \(waitingPrecedence) does not reach \(incomingPrecedence), so \(waiting) stays."
    case .comparePop(let waiting, let waitingPrecedence, let incoming, let incomingPrecedence, let strict):
        if hungarian {
            if strict {
                return "A \(waiting) precedenciája \(waitingPrecedence), a \(incoming)-é \(incomingPrecedence). A \(waitingPrecedence) nagyobb a \(incomingPrecedence)-nél, ezért a \(waiting) kiíródik."
            }
            return "A \(waiting) precedenciája \(waitingPrecedence), a \(incoming)-é \(incomingPrecedence). A \(waitingPrecedence) eléri a \(incomingPrecedence)-t, ezért a \(waiting) kiíródik."
        }
        if strict {
            return "The precedence of \(waiting) is \(waitingPrecedence), and of \(incoming) is \(incomingPrecedence). \(waitingPrecedence) is greater than \(incomingPrecedence), so \(waiting) is written out."
        }
        return "The precedence of \(waiting) is \(waitingPrecedence), and of \(incoming) is \(incomingPrecedence). \(waitingPrecedence) reaches \(incomingPrecedence), so \(waiting) is written out."
    case .writeOut(let symbol, let also):
        if also {
            return hungarian ? "A \(symbol) is kiíródik." : "\(symbol) is written out too."
        }
        return hungarian ? "A \(symbol) kiíródik." : "\(symbol) is written out."
    case .drainTopFirst:
        return hungarian ? "A verem tetővel előre ürül." : "The stack drains top first."
    case .leftParenWall:
        return hungarian ? "A bal zárójel fal, felmegy a veremre." : "The left parenthesis is a wall, and it goes onto the stack."
    case .pullToWall(let symbol, let first):
        if first {
            return hungarian ? "A jobb zárójel a falig lehúzza az operátorokat." : "The right parenthesis pulls the operators to the output until the wall."
        }
        return hungarian ? "A \(symbol) is kiíródik." : "\(symbol) is written out too."
    case .parenthesesVanish:
        return hungarian ? "Mindkét zárójel eltűnik, egyik sem kerül a kimenetre." : "Both parentheses disappear, and neither lands on the output."
    }
}
