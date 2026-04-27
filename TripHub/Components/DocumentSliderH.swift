//
//  DocumentSliderH.swift
//  TripHub
//
//  Created by Andito Rizkyka Rianto on 19/04/26.
//

import SwiftUI

struct DocumentSliderH: View {
    
    @Environment(TripStore.self) private var store
    @State private var searchText = ""
    
    /// Deep link category from widget
    @Binding var deepLinkCategory: DocumentCategory?
    @State var selectedCategory: DocumentCategory?
    
    
    var body: some View {
        // Tambahkan (.horizontal) di sini
        ScrollView(.horizontal, showsIndicators: false) {
            LazyHStack(spacing: 8) {
                ForEach(filteredDocs) { doc in
                    DocumentGridItem(doc: doc, sizePreview: 90)
                        .frame(width: 106)
                }
            }
            .padding(.horizontal, 20) // Gunakan horizontal padding agar item pertama tidak nempel ke pinggir layar
            .padding(.vertical, 20)
        }
        
    }
    
    var filteredDocs: [DocumentModel] {
        store.allDocuments.filter { doc in
            let matchSearch = searchText.isEmpty || doc.name.localizedCaseInsensitiveContains(searchText)
            let matchCat = selectedCategory == nil || doc.category == selectedCategory
            return matchSearch && matchCat
        }
    }
}

#Preview {
    DocumentSliderH(deepLinkCategory: .constant(nil))
        .environment(TripStore())
}
