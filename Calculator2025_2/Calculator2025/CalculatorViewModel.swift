//
//  CalculatorViewModel.swift
//  Calculator2025
//  LUNG Cheung Kiu 22085219d
//  Created by EIE3109 on 7/2/2025.
//  Lab 2, second submission

import Foundation

class CalculatorViewModel: ObservableObject {
    enum Mode {
        case decimal
        case binary
        case hexadecimal
    }
    
    @Published var value = "0"
    @Published var mode: Mode = .decimal
    private var isUserEnteringNumber = false
    private var pendingBinaryOperation: PendingBinaryOperation?
    private var currentOperation: String? // store button pressed
    
    private var accumulator: Double {
        set {
            self.value = newValue == 0 ? "0" : "\(newValue)"
        }
        get {
            return Double(value) ?? 0
        }
    }
    private var operations: Dictionary<String, Operation> {
        switch mode {
        case .decimal:
            return decimalOperations
        case .hexadecimal:
            return hexadecimalOperations
        case .binary:
            return binaryOperations
        }
    }
    private var decimalOperations:Dictionary<String, Operation> = [
        CalcuButton.pi.rawValue: Operation.constant(Double.pi),
        CalcuButton.e.rawValue: Operation.constant(M_E),
        CalcuButton.sin.rawValue: Operation.unaryOperation(sin),
        CalcuButton.cos.rawValue: Operation.unaryOperation(cos),
        CalcuButton.percent.rawValue: Operation.unaryOperation({ $0 / 100 }),
        CalcuButton.negative.rawValue: Operation.unaryOperation({ -$0 }),
        CalcuButton.add.rawValue: Operation.binaryOperation({ $0 + $1 }),
        CalcuButton.subtract.rawValue: Operation.binaryOperation({ $0 - $1 }),
        CalcuButton.multiply.rawValue: Operation.binaryOperation({ $0 * $1 }),
        CalcuButton.divide.rawValue: Operation.binaryOperation({ $0 / $1 }),
        CalcuButton.equal.rawValue: Operation.equals,
        CalcuButton.clear.rawValue: Operation.unaryOperation({ _ in 0 })
    ]
    private var binaryOperations: Dictionary<String, Operation> = [
        CalcuButton.add.rawValue: Operation.binaryOperation({ $0 + $1 }),
        CalcuButton.subtract.rawValue: Operation.binaryOperation({ $0 - $1 }),
        CalcuButton.multiply.rawValue: Operation.binaryOperation({ $0 * $1 }),
        CalcuButton.divide.rawValue: Operation.binaryOperation({ $0 / $1 }),
        CalcuButton.clear.rawValue: Operation.unaryOperation({ _ in 0 }),
        CalcuButton.equal.rawValue: Operation.equals
    ]

    private var hexadecimalOperations: Dictionary<String, Operation> = [
        CalcuButton.add.rawValue: Operation.binaryOperation({ $0 + $1 }),
        CalcuButton.subtract.rawValue: Operation.binaryOperation({ $0 - $1 }),
        CalcuButton.multiply.rawValue: Operation.binaryOperation({ $0 * $1 }),
        CalcuButton.divide.rawValue: Operation.binaryOperation({ $0 / $1 }),
        CalcuButton.clear.rawValue: Operation.unaryOperation({ _ in 0 }),
        CalcuButton.equal.rawValue: Operation.equals
    ]

    private enum Operation {
        case constant(Double)
        case unaryOperation((Double) -> Double)
        case binaryOperation((Double, Double)->Double)
        case equals
    }
    
    var buttons: [[CalcuButton]] {
        switch mode {
        case .decimal:
            return [
                [.pi, .e, .sin, .cos],
                [.clear, .negative, .percent, .divide],
                [.seven, .eight, .nine, .multiply],
                [.four, .five, .six, .subtract],
                [.one, .two, .three, .add],
                [.zero, .decimal, .equal]
            ]
        case .binary:
            return [
                [.empty, .empty, .empty, .empty],
                [.clear, .negative, .empty, .divide],
                [.empty, .empty, .empty, .multiply],
                [.empty, .empty, .empty, .subtract],
                [.one, .empty, .empty, .add],
                [.zero, .empty, .equal]
            ]
        case .hexadecimal:
            return [
                [.A, .B, .C, .D],
                [.clear, .E, .F, .divide],
                [.seven, .eight, .nine, .multiply],
                [.four, .five, .six, .subtract],
                [.one, .two, .three, .add],
                [.zero, .decimal, .equal]
            ]
        }
    }
    
    func didTap(button: CalcuButton) {
        if button.isDigit == true {
            digitPressed(button: button)
        } else {
            operationPressed(button: button)
        }
    }
    private func isBinaryDigit(_ digit: String) -> Bool {
        return digit == "0" || digit == "1"
    }

    private func isHexDigit(_ digit: String) -> Bool {
        return digit.rangeOfCharacter(from: CharacterSet(charactersIn: "0123456789ABCDEFabcdef")) != nil
    }
    func digitPressed(button: CalcuButton) {
        let number = button.rawValue
        
        if mode == .binary && !isBinaryDigit(number) {
            return
        } else if mode == .hexadecimal && !isHexDigit(number) {
            return
        }
        if number == "." {
            if !value.contains(".") {
                value += isUserEnteringNumber ? number : "."
                isUserEnteringNumber = true
            }
        } else {
            if isUserEnteringNumber {
                value += number
            } else {
                value = number == "0" && value == "0" ? "0" : number
                isUserEnteringNumber = true
            }
        }
        if mode == .binary {
            // Convert binary string to decimal
            let decimalValue = convertToDecimal(from: value, mode: mode) ?? 0
            accumulator = decimalValue
        }
        if mode == .hexadecimal {
            let decimalValue = convertToDecimal(from: value, mode: mode) ?? 0
            accumulator = decimalValue
        }
    }
    func toggleMode() {
        switch mode {
        case .decimal:
            mode = .binary
        case .binary:
            mode = .hexadecimal
        case .hexadecimal:
            mode = .decimal
        }
    }
    private struct PendingBinaryOperation {
        let function: (Double, Double) -> Double
        let firstOperand : Double
        
        func perform(with secondOperand: Double) -> Double {
            return function(firstOperand, secondOperand)
        }
    }
    private func performPendingBinaryOperation() {
        if let pendingOperation = pendingBinaryOperation {
            accumulator = pendingOperation.perform(with: accumulator)
            pendingBinaryOperation = nil
            currentOperation = nil
        }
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
            return String(value)
        case .binary:
            return String(intValue, radix: 2)
        case .hexadecimal:
            return String(intValue, radix: 16).uppercased()
        }
    }
    func operationPressed(button: CalcuButton){
        isUserEnteringNumber = false
                
        if let operation = operations[button.rawValue] {
            switch operation {
            case .constant(let resultValue):
                accumulator = resultValue
            case .unaryOperation(let function):
                accumulator = function(accumulator)
            case .binaryOperation(let function):
                pendingBinaryOperation = PendingBinaryOperation(function: function, firstOperand: accumulator)
            case .equals:
                performPendingBinaryOperation()
            }
        } else if mode == .binary {
            if button.rawValue == CalcuButton.equal.rawValue {
                let decimalValue = accumulator
                let binaryResult = Int(decimalValue)
                value = String(binaryResult, radix: 2)
            }
        } else if mode == .hexadecimal {
            if button.rawValue == CalcuButton.equal.rawValue {
                let decimalValue = accumulator
                let hexResult = Int(decimalValue)
                value = String(hexResult, radix: 16).uppercased()
            }
        }
    }
}
