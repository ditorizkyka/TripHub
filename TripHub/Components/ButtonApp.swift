//
//  ButtonApp.swift
//  TripHub
//
//  Created by Andito Rizkyka Rianto on 13/04/26.
//

import SwiftUI

struct ButtonApp: View {
    @State var titleButton: String = "Press Button"
    @State var colorButton: Color = .blue
    @State var action : () -> Void = { print("Test") }
    
    var body: some View {
        Button(action: {
            action()
        }) {
            Text(titleButton)
                .fontWeight(.bold)
                .foregroundStyle(.white)
                .frame(maxWidth: .infinity)
                .frame(height: 50)
                .background(colorButton)
                .clipShape(RoundedRectangle(cornerRadius: 8))
        }
        .padding(.vertical,15)
    }
}

#Preview {
    ButtonApp()
}
