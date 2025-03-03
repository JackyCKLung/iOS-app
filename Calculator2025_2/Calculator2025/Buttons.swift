//
//  Buttons.swift
//  Calculator2025
//  LUNG Cheung Kiu 22085219d
//  Created by EIE3109 on 7/2/2025.
//  Lab 2, second submission

import SwiftUI

enum CalcuButton: String {
    case one = "1"
    case two = "2"
    case three = "3"
    case four = "4"
    case five = "5"
    case six = "6"
    case seven = "7"
    case eight = "8"
    case nine = "9"
    case zero = "0"
    case add = "+"
    case subtract = "-"
    case multiply = "x"
    case divide = "÷" //option / for ÷
    case equal = "="
    case clear = "AC"
    case decimal = "."
    case percent = "%"
    case negative = "+/-"
    case sin = "sin"
    case cos = "cos"
    case pi = "π" //option p for π
    case e = "e"
    case A = "A" // 10
    case B = "B" // 11
    case C = "C" // 12
    case D = "D" // 13
    case E = "E" // 14
    case F = "F" // 15
    case empty = ""
    
    var buttonColor: Color {
        switch self {
        case .add, .subtract, .multiply, .divide, .equal:
            return .orange
        case .clear, .negative, .percent, .sin, .cos, .pi, .e:
            return Color(.lightGray)
        default:
            return Color(UIColor(red: 55/255.0, green: 55/255.0, blue: 55/255.0, alpha: 1))
        }
    }
    
    var isDigit: Bool {
        switch self {
        case .zero, .one, .two, .three, .four, .five, .six, .seven, .eight, .nine, .A, .B, .C, .D, .E, .F, .decimal:
            return true
        default:
            return false
        }
    }
}
