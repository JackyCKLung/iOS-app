//
//  ContentView.swift
//  Calculator2025
//  LUNG Cheung Kiu 22085219d
//  Created by EIE3109 on 7/2/2025.
//  Lab 2, second submission

import SwiftUI

struct ContentView: View {
    
    @StateObject private var calculatorVM = CalculatorViewModel()
    @State private var isLandscape = false
    @State private var lastOperator: String? // To track the last operator pressed

    func buttonWidth(item: CalcuButton) -> CGFloat {
        var width = (UIScreen.main.bounds.width - (5 * 12)) / 4
        if UIDevice.current.userInterfaceIdiom == .pad {
            width *= 0.6
        }
        if isLandscape && UIDevice.current.userInterfaceIdiom == .pad {
            width *= 0.8
        }
        if item == .zero {
            return width*2 + 12
        }
        return width
    }

    func buttonHeight() -> CGFloat {
        var height = (UIScreen.main.bounds.width - (5 * 12)) / 4
        if UIDevice.current.userInterfaceIdiom == .pad {
            height *= 0.6
        }
        if isLandscape && UIDevice.current.userInterfaceIdiom == .pad {
            height *= 0.75 
        }
        return height
    }

    var body: some View {
        ZStack {
            Color.black.edgesIgnoringSafeArea(.all)
            VStack{
                Spacer()
                HStack {
                    Button(action: {
                        calculatorVM.toggleMode()
                    }) {
                        Text(calculatorVM.mode == .decimal ? "D" : calculatorVM.mode == .binary ? "B" : "H")
                            .font(.system(size: 32))
                            .foregroundColor(.white)
                            .frame(width: buttonWidth(item: .pi), height: buttonHeight())
                            .background(Color.gray)
                            .cornerRadius(buttonHeight() / 2)
                    }
                    .padding(.trailing, 10)
                    Text("Mode: \(calculatorVM.mode == .decimal ? "Decimal" : calculatorVM.mode == .binary ? "Binary" : "Hexadecimal")")
                        .font(.system(size: 30))
                        .foregroundColor(.white)
                    Spacer()
                }
                .padding(.leading, 10)

                HStack{
                    Spacer()
                    Text(displayValue())
                        .bold()
                        .font(.system(size: isLandscape ? 80 : 100))
                        .foregroundStyle(.white)
                    if let lastOp = lastOperator { // Display last operator if it exists
                                            Text(lastOp)
                                                .font(.system(size: isLandscape ? 80 : 100))
                                                .foregroundColor(.white)
                                        }
                }
                .padding()
                
                ForEach (calculatorVM.buttons, id: \.self) { row in
                    HStack (spacing: 12) {
                        ForEach(row,id: \.self) { item in
                            Button(action: {
                                                            // Update the lastOperator only for operator buttons
                                                            if "+-*/".contains(item.rawValue) {
                                                                lastOperator = item.rawValue
                                                            } else if item.rawValue == "=" {
                                                                // Reset the operator when equals is pressed
                                                                lastOperator = nil
                                                            } else {
                                                                // Reset the operator when a number is pressed
                                                                lastOperator = nil
                                                            }
                                                            calculatorVM.didTap(button: item)
                                                            print(item.rawValue)
                                                        }, label: {
                                                            Text(item.rawValue)
                                                                .font(.system(size: 32))
                                                                .frame(width: self.buttonWidth(item: item), height: self.buttonHeight())
                                                                .background(item.buttonColor)
                                                                .foregroundColor(.white)
                                                                .cornerRadius(self.buttonHeight() / 2)
                                                        })
                        }
                    }
                    .padding(.bottom, 3)
                }
            }
        }
    }
    private func displayValue() -> String {
        switch calculatorVM.mode {
        case .decimal:
            return calculatorVM.value
        case .binary:
            if let decimalValue = Double(calculatorVM.value) {
                return String(Int(decimalValue), radix: 2)
            }
            return "0"
        case .hexadecimal:
            if let decimalValue = Double(calculatorVM.value) {
                return String(Int(decimalValue), radix: 16).uppercased()
            }
            return "0"
        }
    }
}

#Preview {
    ContentView()
}
