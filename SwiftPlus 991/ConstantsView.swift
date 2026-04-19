//
//  ConstantsView.swift
//  SwiftPlus 991
//
//  Created by BERKAY TURAN on 19.04.2026.
//

import SwiftUI

struct ConstantsView: View {
    @Environment(\.presentationMode) var presentationMode
    var onSelect: (String, String) -> Void
    
  
    let constants = [
        ("mp", "Proton Kütlesi", "1.67262192×10⁻²⁷"),
        ("mn", "Nötron Kütlesi", "1.67492747×10⁻²⁷"),
        ("me", "Elektron Kütlesi", "9.10938356×10⁻³¹"),
        ("h", "Planck Sabiti", "6.62607004×10⁻³⁴"),
        ("c", "Işık Hızı", "299792458"),
        ("g", "Yerçekimi İvmesi", "9.80665"),
        ("R", "Molar Gaz Sabiti", "8.31446261"),
        ("NA", "Avogadro Sabiti", "6.02214085×10²³")
    ]
    
    var body: some View {
        NavigationView {
            List(constants, id: \.0) { constant in
                Button(action: {
                    onSelect(constant.0, constant.2)
                    presentationMode.wrappedValue.dismiss()
                }) {
                    HStack {
                        Text(constant.0).font(.headline).foregroundColor(.blue).frame(width: 40, alignment: .leading)
                        Text(constant.1).font(.subheadline).foregroundColor(.primary)
                        Spacer()
                        Text(constant.2).font(.caption).foregroundColor(.gray)
                    }
                }
            }
            .navigationTitle("Bilimsel Sabitler (CONST)")
            .navigationBarItems(trailing: Button("Kapat") {
                presentationMode.wrappedValue.dismiss()
            })
        }
    }
}
