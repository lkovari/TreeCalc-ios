import Foundation

enum Operations {
    static func executeBinary(_ left: Double, _ right: Double, _ kind: OperatorKind) throws -> Double {
        switch kind {
        case .add:
            return left + right
        case .sub:
            return left - right
        case .mul:
            return left * right
        case .div:
            if right == 0 {
                if left == 0 {
                    throw CalculatorException(kind: .undefined)
                }
                throw CalculatorException(kind: .divisionByZero)
            }
            return left / right
        case .mod:
            if right == 0 {
                throw CalculatorException(kind: .divisionByZero)
            }
            return try finite(roundedRemainder(left, right))
        case .pow:
            return try finite(Foundation.pow(left, right))
        case .and:
            return Double(try toInt32(left) & toInt32(right))
        case .or:
            return Double(try toInt32(left) | toInt32(right))
        case .xor:
            return Double(try toInt32(left) ^ toInt32(right))
        case .lsh:
            let shift = try toInt32(right)
            if shift < 0 || shift > 31 {
                throw CalculatorException(kind: .domain)
            }
            let bits = UInt32(bitPattern: try toInt32(left)) << UInt32(shift)
            return Double(Int32(bitPattern: bits))
        case .not, .neg, .sqrt, .rec, .sin, .cos, .tan, .ln, .log, .exp, .sq, .cube, .fact:
            throw CalculatorException(kind: .malformedExpression)
        }
    }

    static func executeUnary(
        _ operand: Double,
        _ kind: OperatorKind,
        angleMode: AngleMode = .degrees
    ) throws -> Double {
        switch kind {
        case .neg:
            return -operand
        case .not:
            let bits = ~UInt32(bitPattern: try toInt32(operand))
            return Double(Int32(bitPattern: bits))
        case .sqrt:
            if operand < 0 {
                throw CalculatorException(kind: .domain)
            }
            return Foundation.sqrt(operand)
        case .rec:
            if operand == 0 {
                throw CalculatorException(kind: .divisionByZero)
            }
            return 1 / operand
        case .sin:
            return try trigonometric(.sin, operand, angleMode)
        case .cos:
            return try trigonometric(.cos, operand, angleMode)
        case .tan:
            return try trigonometric(.tan, operand, angleMode)
        case .ln:
            if operand <= 0 {
                throw CalculatorException(kind: .domain)
            }
            return Foundation.log(operand)
        case .log:
            if operand <= 0 {
                throw CalculatorException(kind: .domain)
            }
            return Foundation.log10(operand)
        case .exp:
            return try finite(Foundation.exp(operand))
        case .sq:
            return operand * operand
        case .cube:
            return operand * operand * operand
        case .fact:
            return try factorial(operand)
        case .add, .sub, .mul, .div, .mod, .pow, .and, .or, .xor, .lsh:
            throw CalculatorException(kind: .malformedExpression)
        }
    }

    private enum TrigFunction {
        case sin
        case cos
        case tan
    }

    private static func trigonometric(
        _ kind: TrigFunction,
        _ operand: Double,
        _ angleMode: AngleMode
    ) throws -> Double {
        if angleMode == .degrees {
            let reduced = reduceDegrees(operand)
            if let exact = try exactDegreeTrig(kind, reduced) {
                return exact
            }
            return snapped(try rawTrig(kind, reduced * Double.pi / 180))
        }
        if let exact = try exactRadianTrig(kind, operand) {
            return exact
        }
        return snapped(try rawTrig(kind, operand))
    }

    private static func reduceDegrees(_ operand: Double) -> Double {
        if !operand.isFinite {
            return operand
        }
        if abs(operand) > 0x1p53 {
            return operand.truncatingRemainder(dividingBy: 360)
        }
        let whole = Int64(operand.rounded(.towardZero))
        let fraction = operand - Double(whole)
        return Double(whole % 360) + fraction
    }

    private static func canonicalDegrees(_ reduced: Double) -> Double {
        var angle = reduced.truncatingRemainder(dividingBy: 360)
        if angle <= -180 {
            angle += 360
        } else if angle > 180 {
            angle -= 360
        }
        return angle
    }

    private static func exactDegreeTrig(_ kind: TrigFunction, _ degrees: Double) throws -> Double? {
        let angle = canonicalDegrees(degrees)
        let nearest = (angle / 90).rounded() * 90
        if abs(angle - nearest) > 1e-12 {
            return nil
        }
        switch nearest {
        case 0:
            switch kind {
            case .sin: return 0
            case .cos: return 1
            case .tan: return 0
            }
        case 90:
            switch kind {
            case .sin: return 1
            case .cos: return 0
            case .tan: throw CalculatorException(kind: .domain)
            }
        case -90:
            switch kind {
            case .sin: return -1
            case .cos: return 0
            case .tan: throw CalculatorException(kind: .domain)
            }
        case 180, -180:
            switch kind {
            case .sin: return 0
            case .cos: return -1
            case .tan: return 0
            }
        default:
            return nil
        }
    }

    private static func exactRadianTrig(_ kind: TrigFunction, _ radians: Double) throws -> Double? {
        if !radians.isFinite {
            return nil
        }
        let quarters = radians / (Double.pi / 2)
        let nearest = quarters.rounded()
        let slack = max(abs(quarters).ulp * 16, 1e-12)
        if abs(quarters - nearest) > slack || !nearest.isFinite {
            return nil
        }
        var slot = Int(nearest.truncatingRemainder(dividingBy: 4).rounded())
        if slot < 0 {
            slot += 4
        }
        switch slot {
        case 0:
            switch kind {
            case .sin: return 0
            case .cos: return 1
            case .tan: return 0
            }
        case 1:
            switch kind {
            case .sin: return 1
            case .cos: return 0
            case .tan: throw CalculatorException(kind: .domain)
            }
        case 2:
            switch kind {
            case .sin: return 0
            case .cos: return -1
            case .tan: return 0
            }
        case 3:
            switch kind {
            case .sin: return -1
            case .cos: return 0
            case .tan: throw CalculatorException(kind: .domain)
            }
        default:
            return nil
        }
    }

    private static func rawTrig(_ kind: TrigFunction, _ radians: Double) throws -> Double {
        switch kind {
        case .sin:
            return Foundation.sin(radians)
        case .cos:
            return Foundation.cos(radians)
        case .tan:
            return try finite(Foundation.tan(radians))
        }
    }

    private static func roundedRemainder(_ left: Double, _ right: Double) -> Double {
        let quotient = left / right
        if quotient.isFinite {
            let nearest = quotient.rounded()
            let slack = max(abs(quotient).ulp * 8, 1e-12)
            if abs(quotient - nearest) <= slack {
                let remainder = left - right * nearest
                if abs(remainder) <= max(abs(right).ulp * 8, abs(right) * 1e-12) {
                    return 0
                }
                return remainder
            }
        }
        let remainder = left.truncatingRemainder(dividingBy: right)
        if abs(remainder) <= max(abs(right).ulp * 8, abs(right) * 1e-12) {
            return 0
        }
        return remainder
    }

    private static func snapped(_ value: Double) -> Double {
        abs(value) < 1e-15 ? 0 : value
    }

    private static func finite(_ value: Double) throws -> Double {
        if value.isNaN || value.isInfinite {
            throw CalculatorException(kind: .domain)
        }
        return value
    }

    private static func toInt32(_ value: Double) throws -> Int32 {
        if !NumericText.isWhole(value) {
            throw CalculatorException(kind: .bitwiseNonInteger)
        }
        if value > Double(Int32.max) || value < Double(Int32.min) {
            throw CalculatorException(kind: .domain)
        }
        return Int32(value.rounded())
    }

    private static func factorial(_ value: Double) throws -> Double {
        if value < 0 || !NumericText.isWhole(value) {
            throw CalculatorException(kind: .invalidFactorial)
        }
        if value > 170 {
            throw CalculatorException(kind: .domain)
        }
        let n = Int(value.rounded())
        var result = 1.0
        if n >= 2 {
            for i in 2...n {
                result *= Double(i)
            }
        }
        return result
    }
}
