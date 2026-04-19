//
//  CalculatorViewModel.swift
//  SwiftPlus 991
//
//  Created by BERKAY TURAN on 19.04.2026.
//

import SwiftUI
import Combine



class CalculatorViewModel: ObservableObject {
    @Published var inputDisplay = ""
    @Published var resultDisplay = "0"
    
    @Published var isShiftActive = false
    @Published var isAlphaActive = false
    @Published var isDegreeMode = true
    @Published var showGraph = false
    @Published var showConstants = false
    @Published var currentBase = 10
    @Published var isExponentMode = false
    
    @Published var isCalcModeActive = false
    @Published var calcXValue = ""
    
    @Published var lastAnswer = "0"
    @Published var variables: [String: String] = ["A":"0", "B":"0", "C":"0", "D":"0", "X":"0", "Y":"0", "M":"0"]
    
    private var history: [String] = []
    private var historyIndex = -1
    
    func buttonTapped(_ key: String) {
        UIImpactFeedbackGenerator(style: .light).impactOccurred()
        
        if isShiftActive && key == "7" { showConstants = true; isShiftActive = false; return }
        if isShiftActive { handleShiftInput(key); return }
        if isAlphaActive { handleAlphaInput(key); isAlphaActive = false; return }
        
        if isExponentMode {
            let superscriptMap: [String: String] = [
                "0":"⁰", "1":"¹", "2":"²", "3":"³", "4":"⁴",
                "5":"⁵", "6":"⁶", "7":"⁷", "8":"⁸", "9":"⁹", "-":"⁻"
            ]
            if let sup = superscriptMap[key] {
                inputDisplay += sup
                return
            } else if key == "RIGHT" { isExponentMode = false; return }
            else { isExponentMode = false }
        }
        
        switch key {
        case "AC": inputDisplay = ""; resultDisplay = "0"; isShiftActive = false; isAlphaActive = false; currentBase = 10; isExponentMode = false
        case "DEL": if !inputDisplay.isEmpty { inputDisplay.removeLast() }
        case "=": calculate()
        case "SHIFT": isShiftActive.toggle(); isAlphaActive = false
        case "ALPHA": isAlphaActive.toggle(); isShiftActive = false
        case "MODE": showGraph = true
        case "CALC":
            if inputDisplay.contains("X") { isCalcModeActive = true }
        case "UP": navigateHistory(direction: -1)
        case "DOWN": navigateHistory(direction: 1)
        case "Ans": inputDisplay += "Ans"
        case "sin", "cos", "tan", "log", "ln", "√", "abs", "∫": inputDisplay += key
        case "^": isExponentMode = true
        case "x²": inputDisplay += "²"
        case "x⁻¹": inputDisplay += "⁻¹"
        case "×10ˣ": inputDisplay += "×10"; isExponentMode = true
        case "÷": inputDisplay += "÷"
        default: inputDisplay += key
        }
    }
    
    func executeCalcMode() {
        variables["X"] = calcXValue.isEmpty ? "0" : calcXValue
        calculate()
    }
    
    private func handleShiftInput(_ key: String) {
        switch key {
        case "x²": inputDisplay += "³"
        case "^": currentBase = 16; convertResultToBase()
        case "log": currentBase = 2; convertResultToBase()
        case "ln": currentBase = 8; convertResultToBase()
        case "MODE": isDegreeMode.toggle()
        case "sin": inputDisplay += "asin"
        case "cos": inputDisplay += "acos"
        case "tan": inputDisplay += "atan"
        case "hyp": inputDisplay += "abs"
        case "∫": inputDisplay += "d/dx"
        case ")": inputDisplay += ";"
        case "(": inputDisplay += "%"
        case "x⁻¹": inputDisplay += "!" // Faktöriyel işareti
        case "×10ˣ": inputDisplay += "π" // YENİ: SHIFT + x10x = Pi
        default: break
        }
        isShiftActive = false
    }
    
    private func handleAlphaInput(_ key: String) {
        switch key {
        case "(-)": inputDisplay += "A"
        case "°'\"": inputDisplay += "B"
        case "hyp": inputDisplay += "C"
        case "sin": inputDisplay += "D"
        case "cos": inputDisplay += "E"
        case "tan": inputDisplay += "F"
        case ")": inputDisplay += "X"
        case "S<=>D": inputDisplay += "Y"
        case "M+": inputDisplay += "M"
        case "∫": inputDisplay += "dx"
        case "CALC": inputDisplay += "=" // YENİ: ALPHA + CALC = Eşittir Sembolü
        case "×10ˣ": inputDisplay += "e" // YENİ: ALPHA + x10x = e sayısı
        default: break
        }
    }
    
    func addConstant(symbol: String, value: String) {
        variables[symbol] = value
        inputDisplay += symbol
    }
    
    private func calculate() {
        if inputDisplay.isEmpty { return }
        let finalResult = CalculatorLogic.evaluate(inputDisplay, ansValue: lastAnswer, variables: variables, isDegree: isDegreeMode)
        resultDisplay = finalResult
        if finalResult != "Syntax Error" && finalResult != "Math Error" {
            lastAnswer = finalResult
            if history.last != inputDisplay { history.append(inputDisplay) }
            historyIndex = history.count
            if currentBase != 10 { convertResultToBase() }
        }
    }
    
    private func convertResultToBase() {
        guard let doubleValue = Double(lastAnswer), doubleValue.truncatingRemainder(dividingBy: 1) == 0 else {
            resultDisplay = "Tam Sayı Gerekli"
            return
        }
        let intValue = Int(doubleValue)
        switch currentBase {
        case 16: resultDisplay = "h " + String(intValue, radix: 16).uppercased()
        case 2: resultDisplay = "b " + String(intValue, radix: 2)
        case 8: resultDisplay = "o " + String(intValue, radix: 8)
        default: resultDisplay = lastAnswer
        }
    }
    
    private func navigateHistory(direction: Int) {
        if history.isEmpty { return }
        historyIndex += direction
        if historyIndex < 0 { historyIndex = 0 }
        if historyIndex >= history.count { historyIndex = history.count - 1 }
        inputDisplay = history[historyIndex]
    }
}
