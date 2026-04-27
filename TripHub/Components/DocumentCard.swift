////
////  Document.swift
////  TripHub
////
////  Created by Andito Rizkyka Rianto on 13/04/26.
////
//
//
//import SwiftUI
//
//// MARK: - Document Card View (using canonical DocumentModel)
//struct DocumentCard: View {
//    let document: DocumentModel
//
//    /// Map category to a system icon
//    private var thumbnailIcon: String {
//        switch document.category {
//        case .ticket:   return "airplane"
//        case .booking:  return "house.fill"
//        case .identity: return "person.text.rectangle.fill"
//        case .others:   return "doc.fill"
//        }
//    }
//
//    var body: some View {
//        VStack(alignment: .leading, spacing: 8) {
//            // Thumbnail Area
//            ZStack {
//                RoundedRectangle(cornerRadius: 16)
//                    .fill(Color(.systemGray4))
//                    .aspectRatio(4/3, contentMode: .fit)
//
//                Image(systemName: thumbnailIcon)
//                    .font(.system(size: 36))
//                    .foregroundColor(Color(.systemGray2))
//            }
//
//            // Optional: Title label (uncomment if needed)
//            // Text(document.name)
//            //     .font(.caption)
//            //     .foregroundColor(.secondary)
//            //     .lineLimit(1)
//        }
//    }
//}
//
//// MARK: - Documents Grid View
//struct DocumentsExplore: View {
//    // Sample data using canonical DocumentModel
//    @State private var documents: [DocumentModel] = [
//        DocumentModel(name: "Document 1", uploadDate: Date(), size: 0.5, category: .others),
//        DocumentModel(name: "Document 2", uploadDate: Date(), size: 1.2, category: .ticket),
//        DocumentModel(name: "Document 3", uploadDate: Date(), size: 0.8, category: .booking),
//        DocumentModel(name: "Document 4", uploadDate: Date(), size: 2.0, category: .identity),
//        DocumentModel(name: "Document 5", uploadDate: Date(), size: 0.3, category: .others),
//        DocumentModel(name: "Document 6", uploadDate: Date(), size: 1.5, category: .ticket),
//    ]
//
//    // Untuk LazyHGrid, kita menentukan baris (rows), bukan kolom (columns)
//        private let rows = [
//            GridItem(.flexible(), spacing: 16),
//            GridItem(.flexible(), spacing: 16)
//        ]
//
//    var body: some View {
//        NavigationView {
//            ScrollView(.horizontal, showsIndicators: false) {
//                LazyHGrid(rows: rows, spacing: 16) {
//                    ForEach(documents) { document in
//                        DocumentCard(document: document)
//                            .onTapGesture {
//                                // Handle tap — open document, navigate, etc.
//                                print("Tapped: \(document.name)")
//                            }
//                    }
//                }
//                .padding(.top, 8)
//            }
//            
//        }
//    }
//}
