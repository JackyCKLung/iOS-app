//  ver 2
//  CalculatorViewModel.swift
//  Calculator2025
//  LUNG Cheung Kiu 22085219d
//  Created by EIE3109 on 7/2/2025.
//  Lab 2, second submission

import Foundation

class CalculatorViewModel: ObservableObject {
    @Published var isPortrait = true
    var flattenedButtons: [CalcuButton] {
        return buttons.flatMap { $0 }
    }

    enum Mode: String, CaseIterable {
        case decimal = "Decimal"
        case binary = "Binary"
        case hexadecimal = "Hexadecimal"
    }

    @Published var selectedMode: Mode = .decimal {
        didSet {
            convertValueToCurrentMode(oldMode: oldValue)
        }
    }
    @Published var value = "0"
    private var isUserEnteringNumber = false
    private var pendingOperations: [PendingBinaryOperation] = []
    
    // Add the toggleMode function
    func toggleMode() {
        switch selectedMode {
        case .decimal:
            selectedMode = .binary
        case .binary:
            selectedMode = .hexadecimal
        case .hexadecimal:
            selectedMode = .decimal
        }
    }

    var buttons: [[CalcuButton]] {
        switch (selectedMode, isPortrait) {
        case (.decimal, true):
            return [
                [.pi, .e, .sin, .cos],
                [.clear, .negative, .percent, .divide],
                [.seven, .eight, .nine, .multiply],
                [.four, .five, .six, .subtract],
                [.one, .two, .three, .add],
                [.zero, .decimal, .equal]
            ]
        case (.decimal, false):
            return [
                [.pi, .e, .sin, .cos, .clear],
                [.seven, .eight, .nine, .divide, .multiply],
                [.four, .five, .six, .subtract, .add],
                [.one, .two, .three, .percent, .negative],
                [.zero, .decimal, .equal]
            ]
        case (.binary, true):
            return [
                [.empty, .empty, .empty, .empty],
                [.clear, .negative, .empty, .divide],
                [.empty, .empty, .empty, .multiply],
                [.empty, .empty, .empty, .subtract],
                [.one, .empty, .empty, .add],
                [.zero, .empty, .equal]
            ]
        case (.binary, false):
            return [
                [.add, .subtract, .multiply, .divide],
                [.clear, .zero, .one, .equal]
            ]
        case (.hexadecimal, true):
            return [
                [.A, .B, .C, .D],
                [.clear, .E, .F, .divide],
                [.seven, .eight, .nine, .multiply],
                [.four, .five, .six, .subtract],
                [.one, .two, .three, .add],
                [.zero, .decimal, .equal]
            ]
        case (.hexadecimal, false):
            return [
                [.clear, .B, .C, .D, .E, .F, .multiply, .divide],
                [.six, .seven, .eight, .nine, .A, .subtract],
                [.one, .two, .three, .four, .five, .add],
                [.zero, .decimal, .equal]
            ]
        }
    }

    private var accumulator: Double {
        set {
            self.value = convertFromDecimal(newValue, mode: selectedMode)
        }
        get {
            return convertToDecimal(from: value, mode: selectedMode) ?? 0
        }
    }

    private func formatNumber(_ number: Double) -> String {
        let epsilon: Double = 1.0e-10
        if abs(number) < epsilon {
            return "0"
        }

        let formatter = NumberFormatter()
        formatter.numberStyle = .decimal
        formatter.minimumFractionDigits = 0
        formatter.maximumFractionDigits = 10

        return formatter.string(from: NSNumber(value: number)) ?? "0"
    }

    private var operations: Dictionary<String, Operation> = [
        CalcuButton.pi.rawValue: Operation.constant(Double.pi),
        CalcuButton.e.rawValue: Operation.constant(M_E),
        CalcuButton.sin.rawValue: Operation.unary(sin),
        CalcuButton.cos.rawValue: Operation.unary(cos),
        CalcuButton.negative.rawValue: Operation.unary({ -$0 }),
        CalcuButton.percent.rawValue: Operation.unary({ $0 / 100 }),
        CalcuButton.add.rawValue: Operation.binaryOperation({ $0 + $1 }, precedence: 1),
        CalcuButton.subtract.rawValue: Operation.binaryOperation({ $0 - $1 }, precedence: 1),
        CalcuButton.multiply.rawValue: Operation.binaryOperation({ $0 * $1 }, precedence: 2),
        CalcuButton.divide.rawValue: Operation.binaryOperation({ $0 / $1 }, precedence: 2),
        CalcuButton.equal.rawValue: Operation.equals
    ]

    private enum Operation {
        case constant(Double)
        case unary((Double) -> Double)
        case binaryOperation((Double, Double) -> Double, precedence: Int)
        case equals
    }

    private struct PendingBinaryOperation {
        let function: (Double, Double) -> Double
        let firstOperand: Double
        let precedence: Int

        func perform(with secondOperand: Double) -> Double {
            return function(firstOperand, secondOperand)
        }
    }

    func didTap(button: CalcuButton) {
        if button.isDigit {
            digitPressed(button: button)
        } else {
            operationPressed(button: button)
        }
    }

    func digitPressed(button: CalcuButton) {
        let number = button.rawValue

        if isUserEnteringNumber {
            if number == "." && value.contains(".") {
                return
            } else {
                if value == "0" && number != "." {
                    self.value = number
                } else {
                    self.value += number
                }
            }
        } else {
            if number == "." {
                self.value = "0."
            } else {
                self.value = number
            }
            isUserEnteringNumber = true
        }

        switch selectedMode {
        case .binary:
            if !isBinaryDigit(number) {
                return
            }
        case .hexadecimal:
            if !isHexDigit(number) {
                return
            }
        default:
            break
        }
    }

    private func convertValueToCurrentMode(oldMode: Mode) {
        guard let originalValue = convertToDecimal(from: value, mode: oldMode) else {
            value = "0"
            return
        }

        let formattedValue: String
        switch selectedMode {
        case .decimal:
            formattedValue = formatNumber(originalValue)
        case .binary:
            let intValue = Int(originalValue)
            formattedValue = String(intValue, radix: 2)
        case .hexadecimal:
            let intValue = Int(originalValue)
            formattedValue = String(intValue, radix: 16).uppercased()
        }

        value = formattedValue
    }

    private func convertToDecimal(from value: String, mode: Mode) -> Double? {
        switch mode {
        case .decimal:
            return Double(value)
        case .binary:
            return Double(Int(value, radix: 2) ?? 0)
        case .hexadecimal:
            return Double(Int(value, radix: 16) ?? 0)
        }
    }

    private func convertFromDecimal(_ value: Double, mode: Mode) -> String {
        let intValue = Int(value)
        switch mode {
        case .decimal:
            return formatNumber(value)
        case .binary:
            return String(intValue, radix: 2)
        case .hexadecimal:
            return String(intValue, radix: 16).uppercased()
        }
    }

    private func isBinaryDigit(_ digit: String) -> Bool {
        return digit == "0" || digit == "1"
    }

    private func isHexDigit(_ digit: String) -> Bool {
        return digit.rangeOfCharacter(from: CharacterSet(charactersIn: "0123456789ABCDEFabcdef")) != nil
    }

    func operationPressed(button: CalcuButton) {
        isUserEnteringNumber = false

        if let operation = operations[button.rawValue] {
            switch operation {
            case .constant(let resultValue):
                accumulator = resultValue
            case .unary(let function):
                accumulator = function(accumulator)
            case .binaryOperation(let function, let precedence):
                while let lastOperation = pendingOperations.last, lastOperation.precedence >= precedence {
                    performPendingBinaryOperation()
                }
                pendingOperations.append(PendingBinaryOperation(function: function, firstOperand: accumulator, precedence: precedence))
            case .equals:
                while !pendingOperations.isEmpty {
                    performPendingBinaryOperation()
                }
            }
        }

        if button == .clear {
            clear()
        }
    }

    private func performPendingBinaryOperation() {
        if let pendingOperation = pendingOperations.popLast() {
            accumulator = pendingOperation.perform(with: accumulator)
        }
    }

    private func clear() {
        value = "0"
        pendingOperations.removeAll()
        isUserEnteringNumber = false
    }
}
