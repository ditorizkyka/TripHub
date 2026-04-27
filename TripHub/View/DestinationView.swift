//
//  DestinationView.swift
//  TripHub
//
//  Created by Andito Rizkyka Rianto on 13/04/26.
//

import SwiftUI

struct DestinationView: View {
    var body: some View {
        NavigationStack {
            ScrollView {
                VStack {
                    Text("Keep all your essential travel documents in one secure, organized place. Say goodbye to the panic of searching for your passport or boarding pass.")
                        .foregroundStyle(.gray)
                        .padding(.bottom, 15)
                    VStack(alignment: .leading) {
                        Text("All Documents")
                        DocumentsView(deepLinkCategory: .constant(nil))
                        ButtonApp()
                            .padding(.vertical, 15)
                        
                    }
                }
                .navigationTitle("Berangkat KCIC")
            }
            .padding(20)
        }
        
    }
}

#Preview {
    DestinationView()
        .environment(TripStore())
}
