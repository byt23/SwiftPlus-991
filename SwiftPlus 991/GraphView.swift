//
//  GraphView.swift
//  SwiftPlus 991
//
//  Created by BERKAY TURAN on 19.04.2026.
//

import SwiftUI
import Charts

struct GraphView: View {
    @Environment(\.presentationMode) var presentationMode
    var equation: String
    var isDegree: Bool
    
    @State private var dataPoints: [GraphPoint] = []
    @State private var errorMessage = ""
    
    struct GraphPoint: Identifiable {
        let id = UUID()
        let x: Double
        let y: Double
    }
    
    var body: some View {
        VStack {
            HStack {
                Button("Kapat") { presentationMode.wrappedValue.dismiss() }
                    .foregroundColor(.blue)
                Spacer()
                Text("f(x) = \(equation)").font(.headline).monospaced()
                Spacer()
            }
            .padding()
            
            if !errorMessage.isEmpty {
                Text(errorMessage).foregroundColor(.red).padding()
            }
            
            Chart(dataPoints) { point in
                LineMark(
                    x: .value("X", point.x),
                    y: .value("Y", point.y)
                )
                .interpolationMethod(.monotone)
                .foregroundStyle(.green)
            }
            .chartXAxisLabel("X Eksen")
            .chartYAxisLabel("Y Eksen")
            .padding()
            
            Spacer()
        }
        .onAppear {
            generateGraphData()
        }
    }
    
    private func generateGraphData() {
        var points: [GraphPoint] = []
        let rawEquation = equation.isEmpty ? "X" : equation
        
        
        for xVal in stride(from: -10.0, through: 10.0, by: 0.5) {
            
            let resultStr = CalculatorLogic.evaluate(rawEquation, ansValue: "0", variables: ["X": String(xVal), "A":"0", "B":"0", "C":"0", "D":"0", "Y":"0", "M":"0"], isDegree: isDegree)
            
            if let yVal = Double(resultStr) {
                points.append(GraphPoint(x: xVal, y: yVal))
            } else {
                errorMessage = "Bu fonksiyon çizilemiyor."
                return
            }
        }
        dataPoints = points
    }
}
