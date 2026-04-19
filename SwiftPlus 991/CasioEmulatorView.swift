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
            
            VStack(spacing: 10) {
                // MARK: - LCD Ekran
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
                
                // MARK: - Üst Kısım: Fonksiyonlar ve D-PAD
                HStack(alignment: .top) {
                    VStack(spacing: 16) {
                        TopButton(label: "SHIFT", labelColor: .yellow) { vm.buttonTapped("SHIFT") }
                        TopButton(label: "CALC", shiftHint: "SOLVE", alphaHint: "=") { vm.buttonTapped("CALC") }
                    }
                    VStack(spacing: 16) {
                        TopButton(label: "ALPHA", labelColor: .red) { vm.buttonTapped("ALPHA") }
                        TopButton(label: "∫dx", shiftHint: "d/dx", alphaHint: ":") { vm.buttonTapped("∫") }
                    }
                    Spacer()
                    
                    // D-PAD
                    ZStack {
                        RoundedRectangle(cornerRadius: 30).fill(Color(white: 0.3)).frame(width: 80, height: 110).shadow(color: .black, radius: 2, x: 2, y: 3)
                        VStack(spacing: 25) {
                            Button(action: { vm.buttonTapped("UP") }) { Image(systemName: "arrowtriangle.up.fill").foregroundColor(.white).font(.system(size: 10)) }
                            HStack(spacing: 35) {
                                Button(action: { vm.buttonTapped("LEFT") }) { Image(systemName: "arrowtriangle.left.fill").foregroundColor(.white).font(.system(size: 10)) }
                                Button(action: { vm.buttonTapped("RIGHT") }) { Image(systemName: "arrowtriangle.right.fill").foregroundColor(.white).font(.system(size: 10)) }
                            }
                            Button(action: { vm.buttonTapped("DOWN") }) { Image(systemName: "arrowtriangle.down.fill").foregroundColor(.white).font(.system(size: 10)) }
                        }
                    }
                    Spacer()
                    
                    VStack(spacing: 16) {
                        TopButton(label: "MODE", shiftHint: "SETUP") { vm.buttonTapped("MODE") }
                        TopButton(label: "x⁻¹", shiftHint: "x!") { vm.buttonTapped("x⁻¹") }
                    }
                    VStack(spacing: 16) {
                        TopButton(label: "ON") { vm.buttonTapped("AC") }
                        TopButton(label: "log□", shiftHint: "Σ(") { vm.buttonTapped("log") } // Görsel amaçlı
                    }
                }
                .padding(.horizontal, 15)
                
                // MARK: - Bilimsel Tuşlar (Tam Renk Haritası)
                VStack(spacing: 8) {
                    HStack(spacing: 8) {
                        SciButton(label: "■/□", shiftHint: "d/c") { vm.buttonTapped("÷") }
                        SciButton(label: "√", shiftHint: "³√") { vm.buttonTapped("√") }
                        SciButton(label: "x²", shiftHint: "x³", baseHint: "DEC") { vm.buttonTapped("x²") }
                        SciButton(label: "x^■", shiftHint: "x√■", baseHint: "HEX") { vm.buttonTapped("^") }
                        SciButton(label: "log", shiftHint: "10^■", baseHint: "BIN") { vm.buttonTapped("log") }
                        SciButton(label: "ln", shiftHint: "e^■", baseHint: "OCT") { vm.buttonTapped("ln") }
                    }
                    HStack(spacing: 8) {
                        SciButton(label: "(-)", alphaHint: "A") { vm.buttonTapped("-") }
                        SciButton(label: "°'\"", shiftHint: "FACT", alphaHint: "B") { vm.buttonTapped("°'\"") }
                        SciButton(label: "hyp", shiftHint: "Abs", alphaHint: "C") { vm.buttonTapped("hyp") }
                        SciButton(label: "sin", shiftHint: "sin⁻¹", alphaHint: "D") { vm.buttonTapped("sin") }
                        SciButton(label: "cos", shiftHint: "cos⁻¹", alphaHint: "E") { vm.buttonTapped("cos") }
                        SciButton(label: "tan", shiftHint: "tan⁻¹", alphaHint: "F") { vm.buttonTapped("tan") }
                    }
                    HStack(spacing: 8) {
                        SciButton(label: "RCL", shiftHint: "STO") { }
                        SciButton(label: "ENG", shiftHint: "←") { }
                        SciButton(label: "(", shiftHint: "%", alphaHint: "X") { vm.buttonTapped("(") }
                        SciButton(label: ")", shiftHint: ",", alphaHint: "Y") { vm.buttonTapped(")") }
                        SciButton(label: "S<=>D") { }
                        SciButton(label: "M+", shiftHint: "M-", alphaHint: "M") { vm.buttonTapped("M+") }
                    }
                }
                .padding(.horizontal, 10)
                
                // MARK: - Numpad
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
                                NumpadButton(label: key, shiftHint: getNumpadShiftHint(key), alphaHint: getNumpadAlphaHint(key)) { vm.buttonTapped(key) }
                            }
                        }
                    }
                }
                .padding(.horizontal, 10)
                .padding(.bottom, 20)
            }
        }
        .sheet(isPresented: $vm.showGraph) { GraphView(equation: vm.inputDisplay, isDegree: vm.isDegreeMode) }
        .sheet(isPresented: $vm.showConstants) { ConstantsView { symbol, value in vm.addConstant(symbol: symbol, value: value) } }
        .alert("X Değerini Girin", isPresented: $vm.isCalcModeActive) {
            TextField("X = ?", text: $vm.calcXValue).keyboardType(.decimalPad)
            Button("Hesapla", action: vm.executeCalcMode)
            Button("İptal", role: .cancel) { }
        } message: { Text("Ekrana yazdığınız denklem için X değişkeninin değeri.") }
    }
    
    // Numpad İpuçları Haritası
    private func getNumpadShiftHint(_ label: String) -> String {
        switch label {
        case "7": return "CONST"; case "8": return "CONV"; case "9": return "CLR"
        case "1": return "STAT"; case "2": return "CMPLX"; case "3": return "BASE"
        case "4": return "MATRIX"; case "5": return "VECTOR"
        case "AC": return "OFF"; case "DEL": return "INS"
        case "×10ˣ": return "π"; case "Ans": return "DRG▶"
        case "+": return "Pol"; case "-": return "Rec"
        default: return ""
        }
    }
    private func getNumpadAlphaHint(_ label: String) -> String {
        switch label {
        case "×10ˣ": return "e" // ALPHA + x10x = e
        default: return ""
        }
    }
}

// MARK: - Özel Tasarım Buton Sınıfları (Renk İpuçlarıyla Beraber)
struct TopButton: View {
    var label: String; var labelColor: Color = .white
    var shiftHint: String = ""; var alphaHint: String = ""
    var action: () -> Void
    var body: some View {
        Button(action: action) {
            VStack(spacing: 2) {
                HStack(spacing: 0) {
                    Text(shiftHint).font(.system(size: 7, weight: .bold)).foregroundColor(.yellow)
                    Spacer()
                    Text(alphaHint).font(.system(size: 7, weight: .bold)).foregroundColor(.red)
                }
                .frame(width: 32, height: 10)
                
                Circle().fill(Color(white: 0.3)).frame(width: 25, height: 25).shadow(color: .black, radius: 1, x: 1, y: 1)
                Text(label).font(.system(size: 8, weight: .bold)).foregroundColor(labelColor)
            }
        }
    }
}

struct SciButton: View {
    var label: String; var shiftHint: String = ""; var alphaHint: String = ""; var baseHint: String = ""
    var action: () -> Void
    var body: some View {
        Button(action: action) {
            VStack(spacing: 2) {
                HStack(spacing: 0) {
                    Text(shiftHint).font(.system(size: 7, weight: .bold)).foregroundColor(.yellow)
                    Spacer()
                    if baseHint != "" { Text(baseHint).font(.system(size: 7, weight: .bold)).foregroundColor(.cyan) }
                    else { Text(alphaHint).font(.system(size: 7, weight: .bold)).foregroundColor(.red) }
                }
                .frame(height: 10).padding(.horizontal, 2)
                
                RoundedRectangle(cornerRadius: 4).fill(Color(white: 0.2)).frame(height: 28).shadow(color: .black, radius: 1, x: 1, y: 1)
                    .overlay(Text(label).font(.system(size: 11, weight: .semibold)).foregroundColor(.white))
            }
        }
    }
}

struct NumpadButton: View {
    var label: String; var shiftHint: String = ""; var alphaHint: String = ""
    var action: () -> Void
    var body: some View {
        Button(action: action) {
            VStack(spacing: 2) {
                HStack(spacing: 0) {
                    Text(shiftHint).font(.system(size: 8, weight: .bold)).foregroundColor(.yellow)
                    Spacer()
                    Text(alphaHint).font(.system(size: 8, weight: .bold)).foregroundColor(.red)
                }
                .frame(height: 10).padding(.horizontal, 4)
                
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
