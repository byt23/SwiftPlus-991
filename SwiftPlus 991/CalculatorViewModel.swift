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
    
    @Published var lastAnswer = "0"
    @Published var variables: [String: String] = ["A":"0", "B":"0", "C":"0", "D":"0", "X":"0", "Y":"0", "M":"0"]
    
    private var history: [String] = []
    private var historyIndex = -1
    
    func buttonTapped(_ key: String) {
        UIImpactFeedbackGenerator(style: .light).impactOccurred()
        
        
        if isShiftActive && key == "7" {
            showConstants = true
            isShiftActive = false
            return
        }
        
        
        if isShiftActive {
            handleShiftInput(key)
            return
        }
        
        if isAlphaActive {
            handleAlphaInput(key)
            isAlphaActive = false
            return
        }
        
        switch key {
        case "AC": inputDisplay = ""; resultDisplay = "0"; isShiftActive = false; isAlphaActive = false; currentBase = 10
        case "DEL": if !inputDisplay.isEmpty { inputDisplay.removeLast() }
        case "=": calculate()
        case "SHIFT": isShiftActive.toggle(); isAlphaActive = false
        case "ALPHA": isAlphaActive.toggle(); isShiftActive = false
        case "MODE": showGraph = true
        case "UP": navigateHistory(direction: -1)
        case "DOWN": navigateHistory(direction: 1)
        case "Ans": inputDisplay += "Ans"
        case "sin", "cos", "tan", "log", "ln", "√": inputDisplay += "\(key)("
        case "x²": inputDisplay += "²"
        case "x⁻¹": inputDisplay += "⁻¹"
        default: inputDisplay += key
        }
    }
    
    private func handleShiftInput(_ key: String) {
       
        switch key {
        case "x²":
            currentBase = 10; convertResultToBase()
        case "x^■":
            currentBase = 16; convertResultToBase()
        case "log":
            currentBase = 2; convertResultToBase()
        case "ln":
            currentBase = 8; convertResultToBase()
        case "MODE":
            isDegreeMode.toggle()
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
        case ")": inputDisplay += "X"
        case "S<=>D": inputDisplay += "Y"
        case "M+": inputDisplay += "M"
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
