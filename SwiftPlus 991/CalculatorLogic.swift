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
        
        
        mathString = mathString.replacingOccurrences(of: "Ans", with: "(\(ansValue))")
        mathString = mathString.replacingOccurrences(of: "π", with: String(Double.pi))
        mathString = mathString.replacingOccurrences(of: "e", with: String(2.718281828459))
        
        for (key, value) in variables {
            
            mathString = mathString.replacingOccurrences(of: key, with: "(\(value))")
        }
        
        
        mathString = mathString.replacingOccurrences(of: "×", with: "*")
        mathString = mathString.replacingOccurrences(of: "÷", with: "/")
        mathString = mathString.replacingOccurrences(of: ",", with: ".")
        mathString = mathString.replacingOccurrences(of: "²", with: "**2")
        mathString = mathString.replacingOccurrences(of: "⁻¹", with: "**-1")
   
        mathString = mathString.replacingOccurrences(of: "([0-9])([a-zA-Z\\(])", with: "$1*$2", options: .regularExpression)
        mathString = mathString.replacingOccurrences(of: "\\)([0-9a-zA-Z\\(])", with: ")*$1", options: .regularExpression)
        
       
        let openP = mathString.filter { $0 == "(" }.count
        let closeP = mathString.filter { $0 == ")" }.count
        if openP > closeP { mathString += String(repeating: ")", count: openP - closeP) }
        if closeP > openP { mathString = String(repeating: "(", count: closeP - openP) + mathString }
        
        
        mathString = mathString.replacingOccurrences(of: "()", with: "(0)")
        
        
        mathString = solveBasicFunctions(mathString, isDegree: isDegree)
        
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
    
    
    private static func solveBasicFunctions(_ input: String, isDegree: Bool) -> String {
        var str = input
        let functions = ["sin", "cos", "tan", "log", "ln", "√"]
        
        var keepsGoing = true
        var safetyCounter = 0
        
    
        while keepsGoing && safetyCounter < 100 {
            keepsGoing = false
            safetyCounter += 1
            
            for fn in functions {
                
                if let fnRange = str.range(of: "\(fn)(", options: .backwards) {
                    keepsGoing = true
                    
                    var openCount = 0
                    var matchIndex = fnRange.upperBound
                    var found = false
                    
                    let substring = str[fnRange.upperBound...]
                    for (i, char) in substring.enumerated() {
                        if char == "(" { openCount += 1 }
                        else if char == ")" {
                            if openCount == 0 {
                                matchIndex = substring.index(substring.startIndex, offsetBy: i)
                                found = true
                                break
                            } else { openCount -= 1 }
                        }
                    }
                    
                    if found {
                        let innerStr = String(str[fnRange.upperBound..<matchIndex])
                        let fullRange = fnRange.lowerBound...matchIndex
                        
                        
                        if innerStr.rangeOfCharacter(from: CharacterSet.letters) != nil {
                            return "Error"
                        }
                        
                        let safeInner = innerStr.isEmpty ? "0" : innerStr
                        let innerExpr = NSExpression(format: safeInner)
                        
                        if let val = innerExpr.expressionValue(with: nil, context: nil) as? Double {
                            var result: Double = 0
                            if ["sin", "cos", "tan"].contains(fn) {
                                let angle = isDegree ? (val * .pi / 180) : val
                                switch fn {
                                case "sin": result = sin(angle)
                                case "cos": result = cos(angle)
                                case "tan": result = tan(angle)
                                default: break }
                            } else {
                                switch fn {
                                case "log": result = log10(val)
                                case "ln": result = log(val)
                                case "√": result = sqrt(val)
                                default: break }
                            }
                            
                            str.replaceSubrange(fullRange, with: "(\(result))")
                        } else { return "Error" }
                    } else {
                        return "Error"
                    }
                }
            }
        }
        return str
    }
}
