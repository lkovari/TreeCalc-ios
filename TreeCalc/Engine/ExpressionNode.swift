import Foundation

indirect enum ExpressionNode: Equatable {
    case value(Double, String)
    case unary(OperatorKind, ExpressionNode)
    case binary(OperatorKind, ExpressionNode, ExpressionNode)

    func evaluate(angleMode: AngleMode = .degrees, base: NumericBase = .decimal) throws -> Double {
        switch self {
        case .value(let value, _):
            return value
        case .unary(let kind, let operand):
            return try Operations.executeUnary(
                try operand.evaluate(angleMode: angleMode, base: base),
                kind,
                angleMode: angleMode
            )
        case .binary(let kind, let left, let right):
            if kind == .pow, let powered = try realPower(left, right, base: base) {
                return powered
            }
            if kind == .mod,
               let lhs = left.exactFraction(base: base),
               let rhs = right.exactFraction(base: base),
               let remainder = lhs.remainder(dividingBy: rhs) {
                return Double(remainder.num) / Double(remainder.den)
            }
            return try Operations.executeBinary(
                try left.evaluate(angleMode: angleMode, base: base),
                try right.evaluate(angleMode: angleMode, base: base),
                kind
            )
        }
    }

    var childCount: Int {
        switch self {
        case .value: 0
        case .unary: 1
        case .binary: 2
        }
    }

    func childAt(_ index: Int) -> ExpressionNode? {
        switch self {
        case .value:
            return nil
        case .unary(_, let operand):
            return index == 0 ? operand : nil
        case .binary(_, let left, let right):
            if index == 0 { return left }
            if index == 1 { return right }
            return nil
        }
    }

    var operatorKind: OperatorKind? {
        switch self {
        case .value:
            return nil
        case .unary(let kind, _):
            return kind
        case .binary(let kind, _, _):
            return kind
        }
    }

    var raw: String? {
        if case .value(_, let raw) = self {
            return raw
        }
        return nil
    }

    func displayLabel(base: NumericBase, angleMode: AngleMode = .degrees) -> String {
        switch self {
        case .value(_, let raw):
            return raw
        case .unary, .binary:
            let symbol = operatorKind?.treeLabel ?? ""
            guard let value = try? evaluate(angleMode: angleMode, base: base) else {
                return symbol
            }
            let text = DecimalDisplay.present(value: value, base: base, fraction: exactFraction(base: base))
            return "\(symbol) = \(text)"
        }
    }

    func postOrderNodes() -> [ExpressionNode] {
        var nodes: [ExpressionNode] = []
        collectPostOrder(&nodes)
        return nodes
    }

    func pathForPostOrderIndex(_ index: Int) -> String? {
        var paths: [String] = []
        collectPostOrderPaths("root", &paths)
        if index < 0 || index >= paths.count {
            return nil
        }
        return paths[index]
    }

    func exactFraction(base: NumericBase) -> Fraction? {
        switch self {
        case .value(_, let raw):
            return Fraction.fromLiteral(raw, radix: base.radix)
        case .unary(let kind, let operand):
            guard let value = operand.exactFraction(base: base) else { return nil }
            switch kind {
            case .neg:
                return value.negated()
            case .rec:
                return Fraction.reduced(1, 1)?.divided(value)
            case .sq:
                return value.raised(to: 2)
            case .cube:
                return value.raised(to: 3)
            default:
                return nil
            }
        case .binary(let kind, let left, let right):
            guard let lhs = left.exactFraction(base: base), let rhs = right.exactFraction(base: base) else { return nil }
            switch kind {
            case .add:
                return lhs.added(rhs)
            case .sub:
                return lhs.subtracted(rhs)
            case .mul:
                return lhs.multiplied(rhs)
            case .div:
                return lhs.divided(rhs)
            case .mod:
                return lhs.remainder(dividingBy: rhs)
            case .pow:
                if rhs.den == 1 {
                    return lhs.raised(to: rhs.num)
                }
                if lhs.num < 0 && rhs.den % 2 == 0 {
                    return nil
                }
                guard let rooted = lhs.integerRoot(rhs.den) else { return nil }
                return rooted.raised(to: rhs.num)
            default:
                return nil
            }
        }
    }

    private func realPower(_ left: ExpressionNode, _ right: ExpressionNode, base: NumericBase) throws -> Double? {
        guard let exponent = right.exactFraction(base: base),
              let value = left.exactFraction(base: base) else { return nil }
        if exponent.den == 1 {
            guard let powered = value.raised(to: exponent.num) else { return nil }
            return Double(powered.num) / Double(powered.den)
        }
        if value.num < 0 && exponent.den % 2 == 0 {
            throw CalculatorException(kind: .domain)
        }
        if let rooted = value.integerRoot(exponent.den), let powered = rooted.raised(to: exponent.num) {
            return Double(powered.num) / Double(powered.den)
        }
        if value.num < 0 {
            if value.num == Int64.min { return nil }
            let magnitude = Double(-value.num) / Double(value.den)
            let power = Foundation.pow(magnitude, Double(exponent.num) / Double(exponent.den))
            if power.isNaN || power.isInfinite {
                throw CalculatorException(kind: .domain)
            }
            if exponent.num % 2 == 0 {
                return power
            }
            return -power
        }
        return nil
    }

    private func collectPostOrder(_ out: inout [ExpressionNode]) {
        var index = 0
        while index < childCount {
            if let child = childAt(index) {
                child.collectPostOrder(&out)
            }
            index += 1
        }
        out.append(self)
    }

    private func collectPostOrderPaths(_ path: String, _ out: inout [String]) {
        var index = 0
        while index < childCount {
            if let child = childAt(index) {
                child.collectPostOrderPaths("\(path)/\(index)", &out)
            }
            index += 1
        }
        out.append(path)
    }
}
