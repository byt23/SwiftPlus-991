//
//  CasioEmulatorView.swift
//  SwiftPlus 991
//
//  Created by BERKAY TURAN on 19.04.2026.
//

import SwiftUI

struct CasioEmulatorView: View {
    @StateObject private var vm = CalculatorViewModel()
    
    var body: some View {
        ZStack {
            Color(red: 0.15, green: 0.16, blue: 0.17).ignoresSafeArea()
            
            VStack(spacing: 12) {
                
                VStack(alignment: .trailing, spacing: 2) {
                    HStack {
                        Text(vm.isShiftActive ? "S" : " ").foregroundColor(.black)
                        Text(vm.isAlphaActive ? "A" : " ").foregroundColor(.red)
                        Spacer()
                        Text(vm.isDegreeMode ? "D  Math" : "R  Math")
                        
                        Text(vm.currentBase == 10 ? "" : ["16":"HEX", "2":"BIN", "8":"OCT"][String(vm.currentBase)] ?? "")
                            .foregroundColor(.blue)
                    }
                    .font(.system(size: 10, weight: .bold))
                    .padding(.horizontal, 5)
                    
                    Text(vm.inputDisplay.isEmpty ? " " : vm.inputDisplay)
                        .font(.system(size: 24, design: .monospaced))
                        .foregroundColor(.black)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .lineLimit(2)
                        .minimumScaleFactor(0.5)
                    
                    Text(vm.resultDisplay)
                        .font(.system(size: 34, weight: .bold, design: .monospaced))
                        .foregroundColor(.black)
                        .frame(maxWidth: .infinity, alignment: .trailing)
                }
                .padding(8)
                .frame(height: 120)
                .background(Color(red: 0.76, green: 0.83, blue: 0.77))
                .cornerRadius(8)
                .overlay(RoundedRectangle(cornerRadius: 8).stroke(Color.black.opacity(0.5), lineWidth: 3))
                .padding(.horizontal, 15)
                .padding(.top, 20)
                
                
                HStack(alignment: .top) {
                    VStack(spacing: 20) {
                        TopButton(label: "SHIFT", textColor: .yellow) { vm.buttonTapped("SHIFT") }
                        TopButton(label: "CALC", textColor: .white) { }
                    }
                    VStack(spacing: 20) {
                        TopButton(label: "ALPHA", textColor: .red) { vm.buttonTapped("ALPHA") }
                        TopButton(label: "∫dx", textColor: .white) { }
                    }
                    
                    Spacer()
                    
                    
                    ZStack {
                        RoundedRectangle(cornerRadius: 30)
                            .fill(Color(white: 0.3))
                            .frame(width: 80, height: 110)
                            .shadow(color: .black, radius: 2, x: 2, y: 3)
                        
                        VStack(spacing: 25) {
                            Button(action: { vm.buttonTapped("UP") }) { Image(systemName: "arrowtriangle.up.fill").foregroundColor(.white).font(.system(size: 10)) }
                            HStack(spacing: 35) {
                                Button(action: { }) { Image(systemName: "arrowtriangle.left.fill").foregroundColor(.white).font(.system(size: 10)) }
                                Button(action: { }) { Image(systemName: "arrowtriangle.right.fill").foregroundColor(.white).font(.system(size: 10)) }
                            }
                            Button(action: { vm.buttonTapped("DOWN") }) { Image(systemName: "arrowtriangle.down.fill").foregroundColor(.white).font(.system(size: 10)) }
                        }
                    }
                    
                    Spacer()
                    
                    VStack(spacing: 20) {
                        TopButton(label: "MODE", textColor: .white) { vm.buttonTapped("MODE") }
                        TopButton(label: "x⁻¹", textColor: .white) { vm.buttonTapped("x⁻¹") }
                    }
                    VStack(spacing: 20) {
                        TopButton(label: "ON", textColor: .white) { vm.buttonTapped("AC") }
                        TopButton(label: "log□", textColor: .white) { }
                    }
                }
                .padding(.horizontal, 15)
                
          
                VStack(spacing: 10) {
                    HStack(spacing: 8) {
                        SciButton(label: "■/□", shiftHint: "", alphaHint: "") { }
                        SciButton(label: "√", shiftHint: "", alphaHint: "") { vm.buttonTapped("√") }
                        SciButton(label: "x²", shiftHint: "DEC", alphaHint: "") { vm.buttonTapped("x²") }
                        SciButton(label: "x^■", shiftHint: "HEX", alphaHint: "") { }
                        SciButton(label: "log", shiftHint: "BIN", alphaHint: "") { vm.buttonTapped("log") }
                        SciButton(label: "ln", shiftHint: "OCT", alphaHint: "") { vm.buttonTapped("ln") }
                    }
                    HStack(spacing: 8) {
                        SciButton(label: "(-)", shiftHint: "", alphaHint: "A") { vm.buttonTapped("(-)") }
                        SciButton(label: "°'\"", shiftHint: "FACT", alphaHint: "B") { vm.buttonTapped("°'\"") }
                        SciButton(label: "hyp", shiftHint: "abs", alphaHint: "C") { vm.buttonTapped("hyp") }
                        SciButton(label: "sin", shiftHint: "sin⁻¹", alphaHint: "D") { vm.buttonTapped("sin") }
                        SciButton(label: "cos", shiftHint: "cos⁻¹", alphaHint: "E") { vm.buttonTapped("cos") }
                        SciButton(label: "tan", shiftHint: "tan⁻¹", alphaHint: "F") { vm.buttonTapped("tan") }
                    }
                    HStack(spacing: 8) {
                        SciButton(label: "RCL", shiftHint: "STO", alphaHint: "") { }
                        SciButton(label: "ENG", shiftHint: "←", alphaHint: "") { }
                        SciButton(label: "(", shiftHint: "%", alphaHint: "") { vm.buttonTapped("(") }
                        SciButton(label: ")", shiftHint: ",", alphaHint: "X") { vm.buttonTapped(")") }
                        SciButton(label: "S<=>D", shiftHint: "", alphaHint: "Y") { vm.buttonTapped("S<=>D") }
                        SciButton(label: "M+", shiftHint: "M-", alphaHint: "M") { vm.buttonTapped("M+") }
                    }
                }
                .padding(.horizontal, 10)
                
               
                let numpad = [
                    ["7", "8", "9", "DEL", "AC"],
                    ["4", "5", "6", "×", "÷"],
                    ["1", "2", "3", "+", "-"],
                    ["0", ".", "×10ˣ", "Ans", "="]
                ]
                
                Grid(horizontalSpacing: 10, verticalSpacing: 12) {
                    ForEach(numpad, id: \.self) { row in
                        GridRow {
                            ForEach(row, id: \.self) { key in
                                NumpadButton(label: key, shiftHint: getNumpadShiftHint(key)) { vm.buttonTapped(key) }
                            }
                        }
                    }
                }
                .padding(.horizontal, 10)
                .padding(.bottom, 20)
            }
        }
        .sheet(isPresented: $vm.showGraph) {
            GraphView(equation: vm.inputDisplay, isDegree: vm.isDegreeMode)
        }
        .sheet(isPresented: $vm.showConstants) {
            ConstantsView { symbol, value in
                vm.addConstant(symbol: symbol, value: value)
            }
        }
    }
    
    private func getNumpadShiftHint(_ label: String) -> String {
        switch label {
        case "7": return "CONST"
        case "8": return "CONV"
        case "9": return "CLR"
        case "1": return "STAT"
        case "2": return "CMPLX"
        case "3": return "BASE"
        case "4": return "MATRIX"
        case "5": return "VECTOR"
        case "AC": return "OFF"
        case "DEL": return "INS"
        case "×10ˣ": return "π"
        case "Ans": return "DRG▶"
        default: return ""
        }
    }
}


struct TopButton: View {
    var label: String; var textColor: Color; var action: () -> Void
    var body: some View {
        Button(action: action) {
            VStack(spacing: 2) {
                Circle().fill(Color(white: 0.3)).frame(width: 25, height: 25).shadow(color: .black, radius: 1, x: 1, y: 1)
                Text(label).font(.system(size: 8, weight: .bold)).foregroundColor(textColor)
            }
        }
    }
}

struct SciButton: View {
    var label: String; var shiftHint: String; var alphaHint: String; var action: () -> Void
    var body: some View {
        Button(action: action) {
            VStack(spacing: 2) {
                
                HStack(spacing: 0) {
                    Text(shiftHint).font(.system(size: 8, weight: .bold)).foregroundColor(.yellow)
                    Spacer()
                    Text(alphaHint).font(.system(size: 8, weight: .bold)).foregroundColor(.red)
                }
                .frame(height: 10).padding(.horizontal, 2)
                
                RoundedRectangle(cornerRadius: 4).fill(Color(white: 0.2)).frame(height: 28).shadow(color: .black, radius: 1, x: 1, y: 1)
                    .overlay(Text(label).font(.system(size: 11, weight: .semibold)).foregroundColor(.white))
            }
        }
    }
}

struct NumpadButton: View {
    var label: String; var shiftHint: String; var action: () -> Void
    var body: some View {
        Button(action: action) {
            VStack(spacing: 2) {
               
                Text(shiftHint).font(.system(size: 9, weight: .bold)).foregroundColor(.yellow).frame(height: 10)
                
                RoundedRectangle(cornerRadius: 6).fill(getBgColor(label)).frame(height: 45).shadow(color: .black.opacity(0.6), radius: 2, x: 2, y: 3)
                    .overlay(Text(label).font(.system(size: label.count > 1 ? 14 : 20, weight: ["0","1","2","3","4","5","6","7","8","9","."].contains(label) ? .regular : .bold)).foregroundColor(getTextColor(label)))
            }
        }
    }
    
    func getBgColor(_ label: String) -> Color {
        if label == "DEL" || label == "AC" { return Color(red: 0.35, green: 0.65, blue: 0.45) }
        if ["0","1","2","3","4","5","6","7","8","9","."].contains(label) { return Color(white: 0.85) }
        return Color(white: 0.4)
    }
    
    func getTextColor(_ label: String) -> Color {
        if label == "DEL" || label == "AC" || ["0","1","2","3","4","5","6","7","8","9","."].contains(label) { return .black }
        return .white
    }
}
