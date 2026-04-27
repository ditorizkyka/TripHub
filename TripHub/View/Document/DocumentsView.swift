import SwiftUI

struct DocumentsView: View {
    @Environment(TripStore.self) private var store
    @State private var searchText = ""
    @State private var selectedCategory: DocumentCategory? = nil
    
    /// Deep link category from widget
    @Binding var deepLinkCategory: DocumentCategory?
    
    /// Grid Layout: 3 Kolom
    let columns = [
        GridItem(.flexible(), spacing: 20),
        GridItem(.flexible(), spacing: 20),
        GridItem(.flexible(), spacing: 20)
    ]
    
    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                // 1. Filter Chips (Horizontal Scroll)
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 12) {
                        // Button "All" atau Clear Selection
                        FilterChip(title: "All", isSelected: selectedCategory == nil) {
                            selectedCategory = nil
                        }
                        
                        ForEach(DocumentCategory.allCases, id: \.self) { cat in
                            FilterChip(title: cat.rawValue, isSelected: selectedCategory == cat) {
                                selectedCategory = cat
                            }
                        }
                    }
                    .padding(.horizontal)
                    .padding(.vertical, 12)
                }
                .background(Color(.systemBackground))
                
                // 2. Grid Dokumen
                if filteredDocs.isEmpty {
                    Spacer()
                    VStack(spacing: 12) {
                        Image(systemName: "doc.badge.plus")
                            .font(.system(size: 50))
                            .foregroundColor(.gray.opacity(0.4))
                        Text("No documents found")
                            .font(.title3)
                            .fontWeight(.semibold)
                            .foregroundColor(.secondary)
                        if selectedCategory != nil {
                            Text("Try selecting a different category")
                                .font(.subheadline)
                                .foregroundColor(.secondary)
                        } else {
                            Text("Upload documents via Quick Upload")
                                .font(.subheadline)
                                .foregroundColor(.secondary)
                        }
                    }
                    Spacer()
                } else {
                    ScrollView {
                        LazyVGrid(columns: columns, spacing: 25) {
                            ForEach(filteredDocs) { doc in
                                DocumentGridItem(doc: doc)
                            }
                        }
                        .padding()
                    }
                }
            }
            .navigationTitle("Documents")
            .searchable(text: $searchText, placement: .navigationBarDrawer(displayMode: .always), prompt: "Search")
            .onAppear {
                // Handle deep link category from widget
                if let category = deepLinkCategory {
                    selectedCategory = category
                    deepLinkCategory = nil
                }
            }
            .onChange(of: deepLinkCategory) { _, newValue in
                if let category = newValue {
                    selectedCategory = category
                    deepLinkCategory = nil
                }
            }
        }
    }
    
    /// Logika Filter — uses TripStore's allDocuments
    var filteredDocs: [DocumentModel] {
        store.allDocuments.filter { doc in
            let matchSearch = searchText.isEmpty || doc.name.localizedCaseInsensitiveContains(searchText)
            let matchCat = selectedCategory == nil || doc.category == selectedCategory
            return matchSearch && matchCat
        }
    }
}





#Preview {
    DocumentsView(deepLinkCategory: .constant(nil))
        .environment(TripStore())
}
