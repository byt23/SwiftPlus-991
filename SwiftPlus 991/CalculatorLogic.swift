//
//  CalculatorLogic.swift
//  SwiftPlus 991
//
//  Created by BERKAY TURAN on 19.04.2026.
//

import Foundation

struct CalculatorLogic {
    static func evaluate(_ input: String, ansValue: String, variables: [String: String], isDegree: Bool) -> String {
        if input.isEmpty { return "0" }
        var mathString = input
        
        // YENİ: İntegralin sonundaki estetik "dx" yazısını, hesaplamayı bozmaması için temizler.
        mathString = mathString.replacingOccurrences(of: "\\)dx", with: ")", options: .regularExpression)
        mathString = mathString.replacingOccurrences(of: "dx$", with: "", options: .regularExpression)
        
        mathString = mathString.replacingOccurrences(of: "Ans", with: "(\(ansValue))")
        mathString = mathString.replacingOccurrences(of: "π", with: String(Double.pi))
        mathString = mathString.replacingOccurrences(of: "e", with: String(2.718281828459))
        
        for (key, value) in variables {
            mathString = mathString.replacingOccurrences(of: key, with: "(\(value))")
        }
        
        mathString = mathString.replacingOccurrences(of: "×", with: "*")
        mathString = mathString.replacingOccurrences(of: "÷", with: "/")
        mathString = mathString.replacingOccurrences(of: ",", with: ".")
        mathString = mathString.replacingOccurrences(of: "%", with: "*0.01")
        mathString = mathString.replacingOccurrences(of: ";", with: ",")
        
        let superscriptMap: [Character: Character] = [
            "⁰":"0", "¹":"1", "²":"2", "³":"3", "⁴":"4", "⁵":"5",
            "⁶":"6", "⁷":"7", "⁸":"8", "⁹":"9", "⁻":"-"
        ]
        
        var processedString = ""
        var inSuperscript = false
        
        for char in mathString {
            if let normalChar = superscriptMap[char] {
                if !inSuperscript { inSuperscript = true; processedString += "**(" }
                processedString.append(normalChar)
            } else {
                if inSuperscript { inSuperscript = false; processedString += ")" }
                processedString.append(char)
            }
        }
        if inSuperscript { processedString += ")" }
        mathString = processedString
        
        mathString = mathString.replacingOccurrences(of: "([0-9])([a-zA-Z\\(])", with: "$1*$2", options: .regularExpression)
        mathString = mathString.replacingOccurrences(of: "\\)([0-9a-zA-Z\\(])", with: ")*$1", options: .regularExpression)
        
        let openP = mathString.filter { $0 == "(" }.count
        let closeP = mathString.filter { $0 == ")" }.count
        if openP > closeP { mathString += String(repeating: ")", count: openP - closeP) }
        if closeP > openP { mathString = String(repeating: "(", count: closeP - openP) + mathString }
        mathString = mathString.replacingOccurrences(of: "()", with: "(0)")
        
        mathString = solveBasicFunctions(mathString, variables: variables, isDegree: isDegree)
        if mathString == "Error" { return "Syntax Error" }
        
        let invalidChars = CharacterSet.letters
        if mathString.rangeOfCharacter(from: invalidChars) != nil { return "Syntax Error" }
        
        do {
            let expression = NSExpression(format: mathString)
            if let result = expression.expressionValue(with: nil, context: nil) as? Double {
                if result.isNaN || result.isInfinite { return "Math Error" }
                let formatter = NumberFormatter()
                formatter.minimumFractionDigits = 0
                formatter.maximumFractionDigits = 8
                formatter.decimalSeparator = "."
                return formatter.string(from: NSNumber(value: result)) ?? "Hata"
            }
        } catch { return "Syntax Error" }
        
        return "Syntax Error"
    }
    
    private static func solveBasicFunctions(_ input: String, variables: [String: String], isDegree: Bool) -> String {
        var str = input
        let functions = ["asin", "acos", "atan", "sin", "cos", "tan", "log", "ln", "√", "abs", "∫", "d/dx"]
        var keepsGoing = true; var safetyCounter = 0
        
        while keepsGoing && safetyCounter < 100 {
            keepsGoing = false; safetyCounter += 1
            for fn in functions {
                if let fnRange = str.range(of: "\(fn)(", options: .backwards) {
                    keepsGoing = true; var openCount = 0; var matchIndex = fnRange.upperBound; var found = false
                    let substring = str[fnRange.upperBound...]
                    for (i, char) in substring.enumerated() {
                        if char == "(" { openCount += 1 }
                        else if char == ")" {
                            if openCount == 0 { matchIndex = substring.index(substring.startIndex, offsetBy: i); found = true; break }
                            else { openCount -= 1 }
                        }
                    }
                    if found {
                        let innerStr = String(str[fnRange.upperBound..<matchIndex])
                        let fullRange = fnRange.lowerBound...matchIndex
                        
                        if fn == "∫" || fn == "d/dx" {
                            let parts = innerStr.components(separatedBy: ";")
                            if fn == "∫" && parts.count == 3 {
                                let expr = parts[0]; let aStr = evaluate(parts[1], ansValue: "0", variables: variables, isDegree: isDegree)
                                let bStr = evaluate(parts[2], ansValue: "0", variables: variables, isDegree: isDegree)
                                if let a = Double(aStr), let b = Double(bStr) {
                                    let n = 100; let h = (b - a) / Double(n); var sum = 0.0
                                    for i in 0...n {
                                        let x = a + Double(i) * h; var tempVars = variables; tempVars["X"] = String(x)
                                        let yStr = evaluate(expr, ansValue: "0", variables: tempVars, isDegree: isDegree)
                                        let y = Double(yStr) ?? 0.0
                                        let weight = (i == 0 || i == n) ? 1.0 : (i % 2 == 0 ? 2.0 : 4.0)
                                        sum += weight * y
                                    }
                                    let result = (sum * h) / 3.0
                                    str.replaceSubrange(fullRange, with: "(\(result))"); continue
                                } else { return "Error" }
                            }
                            else if fn == "d/dx" && parts.count == 2 {
                                let expr = parts[0]
                                let xStr = evaluate(parts[1], ansValue: "0", variables: variables, isDegree: isDegree)
                                if let targetX = Double(xStr) {
                                    let h = 0.000001
                                    var varsPlus = variables; varsPlus["X"] = String(targetX + h)
                                    var varsMinus = variables; varsMinus["X"] = String(targetX - h)
                                    let yPlusStr = evaluate(expr, ansValue: "0", variables: varsPlus, isDegree: isDegree)
                                    let yMinusStr = evaluate(expr, ansValue: "0", variables: varsMinus, isDegree: isDegree)
                                    if let yPlus = Double(yPlusStr), let yMinus = Double(yMinusStr) {
                                        let derivative = (yPlus - yMinus) / (2 * h)
                                        let cleanResult = round(derivative * 100000) / 100000
                                        str.replaceSubrange(fullRange, with: "(\(cleanResult))"); continue
                                    } else { return "Error" }
                                } else { return "Error" }
                            } else { return "Error" }
                        }
                        
                        if innerStr.rangeOfCharacter(from: CharacterSet.letters) != nil { return "Error" }
                        let safeInner = innerStr.isEmpty ? "0" : innerStr
                        let innerExpr = NSExpression(format: safeInner)
                        if let val = innerExpr.expressionValue(with: nil, context: nil) as? Double {
                            var result: Double = 0
                            switch fn {
                            case "sin": result = sin(isDegree ? (val * .pi / 180) : val)
                            case "cos": result = cos(isDegree ? (val * .pi / 180) : val)
                            case "tan": result = tan(isDegree ? (val * .pi / 180) : val)
                            case "asin": result = isDegree ? (asin(val) * 180 / .pi) : asin(val)
                            case "acos": result = isDegree ? (acos(val) * 180 / .pi) : acos(val)
                            case "atan": result = isDegree ? (atan(val) * 180 / .pi) : atan(val)
                            case "log": result = log10(val); case "ln": result = log(val); case "√": result = sqrt(val); case "abs": result = abs(val)
                            default: break
                            }
                            str.replaceSubrange(fullRange, with: "(\(result))")
                        } else { return "Error" }
                    } else { return "Error" }
                }
            }
        }
        return str
    }
}
