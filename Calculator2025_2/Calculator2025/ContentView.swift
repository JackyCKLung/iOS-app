//  ver 2
//  ContentView.swift
//  Calculator2025
//  LUNG Cheung Kiu 22085219d
//  Created by EIE3109 on 7/2/2025.
//  Lab 2, second submission


import SwiftUI

struct DeviceRotationViewModifier: ViewModifier {
    let action: (UIDeviceOrientation) -> Void

    func body(content: Content) -> some View {
        content
            .onAppear()
            .onReceive(NotificationCenter.default.publisher(for: UIDevice.orientationDidChangeNotification)) { _ in
                action(UIDevice.current.orientation)
            }
    }
}

extension View {
    func onRotate(perform action: @escaping (UIDeviceOrientation) -> Void) -> some View {
        self.modifier(DeviceRotationViewModifier(action: action))
    }
}

struct ContentView: View {
    @StateObject private var calculatorVM = CalculatorViewModel()
    @State private var isLandscape = false
    @State private var lastOperator: String?

    private func buttonWidth(item: CalcuButton) -> CGFloat {
        let baseWidth = isLandscape ? UIScreen.main.bounds.height / 12 : UIScreen.main.bounds.width / 5
        if item == .zero {
            return baseWidth * 2 + buttonSpacing
        }
        return baseWidth
    }

    private func buttonHeight() -> CGFloat {
        return isLandscape ? UIScreen.main.bounds.height / 12 : UIScreen.main.bounds.width / 5
    }

    private var buttonSpacing: CGFloat {
        return isLandscape ? 8 : 12
    }

    var body: some View {
        ZStack {
            Color.black.edgesIgnoringSafeArea(.all)
            VStack {
                Spacer()
                HStack {
                    Button(action: {
                        calculatorVM.toggleMode()
                    }) {
                        Text(calculatorVM.selectedMode == .decimal ? "D" : calculatorVM.selectedMode == .binary ? "B" : "H")
                            .font(.system(size: 32))
                            .foregroundColor(.white)
                            .frame(width: buttonWidth(item: .pi), height: buttonHeight())
                            .background(Color.gray)
                            .cornerRadius(buttonHeight() / 2)
                    }
                    .padding(.trailing, 10)
                    Text("Mode: \(calculatorVM.selectedMode.rawValue)") // Use rawValue for display
                        .font(.system(size: 30))
                        .foregroundColor(.white)
                    Spacer()
                }
                .padding(.leading, 10)

                HStack {
                    Spacer()
                    Text(calculatorVM.value)
                        .bold()
                        .font(.system(size: isLandscape ? 80 : 100))
                        .foregroundColor(.white)

                    if let lastOp = lastOperator {
                        Text(lastOp)
                            .font(.system(size: isLandscape ? 80 : 100))
                            .foregroundColor(.white)
                    }
                }
                .padding()

                ForEach(calculatorVM.buttons, id: \.self) { row in
                    HStack(spacing: 12) {
                        ForEach(row, id: \.self) { item in
                            Button(action: {
                                if "+-x÷".contains(item.rawValue) {
                                    lastOperator = item.rawValue
                                } else if item.rawValue == "=" {
                                    lastOperator = nil
                                } else {
                                    lastOperator = nil
                                }
                                calculatorVM.didTap(button: item)
                            }) {
                                Text(item.rawValue)
                                    .font(.system(size: 32))
                                    .frame(width: buttonWidth(item: item), height: buttonHeight())
                                    .background(item.buttonColor)
                                    .foregroundColor(.white)
                                    .cornerRadius(buttonHeight() / 2)
                            }
                        }
                    }
                    .padding(.bottom, 3)
                }
            }
        }
        .onRotate { orientation in
            isLandscape = orientation.isLandscape
            calculatorVM.isPortrait = !orientation.isLandscape
        }
    }
}

#Preview {
    ContentView()
}
