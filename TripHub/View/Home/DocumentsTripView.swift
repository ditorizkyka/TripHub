//
//  DocumentsTripView.swift
//  TripHub
//
//  Created by Andito Rizkyka Rianto on 19/04/26.
//

import SwiftUI

struct DocumentsTripView: View {
    @State private var deepLinkCategory: DocumentCategory? = nil

    var initialCategory: DocumentCategory? = nil
    
    var body: some View {
        ScrollView {
            VStack(alignment: .leading) {
                Text("Keep your documents close with TripHub")
                    .font(.subheadline)
                    .foregroundColor(.secondary)
                DocumentsExplore(deepLinkCategory: $deepLinkCategory)
            }
            .padding()
            
            
        }
        .navigationTitle(Text("Trip Documents"))
        .onAppear {
            if deepLinkCategory == nil {
                deepLinkCategory = initialCategory
            }
        }
        
    }
}

#Preview {
        DocumentsTripView()
}
