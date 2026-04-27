import SwiftUI
import UniformTypeIdentifiers

// MARK: - Models

struct TripDocument: Identifiable {
    let id = UUID()
    var name: String
    var type: DocumentType
    
    enum DocumentType {
        case pdf, image, file
        
        var icon: String {
            switch self {
            case .pdf:   return "doc.fill"
            case .image: return "photo.fill"
            case .file:  return "doc.fill"
            }
        }
        
        var iconColor: Color {
            switch self {
            case .pdf:   return .white
            case .image: return .white
            case .file:  return .white
            }
        }
    }
}

struct FolderSection: Identifiable {
    let id = UUID()
    var title: String
    var icon : String
    var category : DocumentCategory
    var documents: [TripDocument]
    var isExpanded: Bool = false
    var zIndex: Double
    var themeColor: Color
}

// MARK: - Document Thumbnail

struct DocumentThumbnail: View {
    let document: TripDocument
    
    var body: some View {
        VStack(spacing: 6) {
            ZStack {
                RoundedRectangle(cornerRadius: 10)
                    .fill(Color(.secondarySystemBackground))
                    .frame(width: 72, height: 80)
                
                Image(systemName: document.type.icon)
                    .font(.system(size: 28, weight: .medium))
                    .foregroundColor(document.type.iconColor)
            }
            
            Text(document.name)
                .font(.system(size: 10, weight: .regular))
                .foregroundColor(.primary.opacity(0.7))
                .lineLimit(2)
                .multilineTextAlignment(.center)
                .frame(width: 72)
        }
    }
}

// MARK: - Add Document Button

//struct AddDocumentButton: View {
//    let action: () -> Void
//    
//    var body: some View {
//        Button(action: action) {
//            HStack(spacing: 6) {
//                Image(systemName: "plus.circle.fill")
//                    .font(.system(size: 15))
//                Text("Add Document")
//                    .font(.system(size: 13, weight: .medium))
//            }
//            .foregroundColor(.accentColor)
//            .padding(.vertical, 8)
//            .padding(.horizontal, 14)
//            .background(
//                RoundedRectangle(cornerRadius: 10)
//                    .fill(Color.accentColor.opacity(0.12))
//            )
//        }
//        .buttonStyle(.plain)
//    }
//}

// MARK: - Folder Card

struct FolderCard: View {
    @Binding var section: FolderSection
    let onAddDocument: () -> Void
    
    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            // Header / Tab
            Button(action: {
                withAnimation(.spring(response: 0.38, dampingFraction: 0.82)) {
                    section.isExpanded.toggle()
                }
            }) {
                HStack() {
                    ZStack {
                        Image(systemName: section.icon)
                            .font(.title)
                            .foregroundStyle(.white)
                    }
                    .frame(width: 50, height: 50)
                    .background(section.themeColor)
                    .cornerRadius(10)

                    VStack(alignment: .leading, spacing: 7) {
                        Text(section.title)
                            .font(.headline)
                            .foregroundStyle(.primary)
                        if !section.documents.isEmpty {
                            Text("\(section.documents.count) Documents")
                                .font(.subheadline)
                                .foregroundColor(.secondary)
                        } else {
                            Text("No Documents")
                                .font(.subheadline)
                                .foregroundColor(.secondary)
                        }
                    }
                    Spacer()
                    Image(systemName: section.isExpanded ? "chevron.up" : "chevron.down")
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                        .animation(.easeInOut(duration: 0.2), value: section.isExpanded)
                }
                .padding(.horizontal, 18)
                .padding(.vertical, 12)
            }
            .buttonStyle(.plain)
            
            // Expanded Content
            if section.isExpanded {
                if section.documents.isEmpty {
                    Divider()
                        .padding(.horizontal, 18)
                    
                    HStack {
                        Spacer()
                        Text("No Documents in this folder. Add your first document here!")
                            .font(.caption)
                            .foregroundStyle(.secondary)
                            .padding()
                            .multilineTextAlignment(.center)
                        Spacer()
                    }
                    
                    Divider()
                        .padding(.horizontal, 18)
                    
//                    HStack {
//                        AddDocumentButton(action: onAddDocument)
//                        Spacer()
//                    }
//                    .padding(.horizontal, 18)
//                    .padding(.vertical, 12)
                } else {
                    Divider()
                        .padding(.horizontal, 18)
                    
                    DocumentSliderH(
                        deepLinkCategory: .constant(nil),
                        selectedCategory: section.category
                    )
                    
                    Divider()
                        .padding(.horizontal, 18)
                    
//                    HStack {
//                        AddDocumentButton(action: onAddDocument)
//                        Spacer()
//                    }
//                    .padding(.horizontal, 18)
//                    .padding(.vertical, 12)
                }
            }
        }
        .background(
            RoundedRectangle(cornerRadius: 18)
                .fill(Color(.secondarySystemBackground))
        )
    }
}

// MARK: - Main Trip Documents View

struct TripDocumentsView: View {
    var store: TripStore
    
    /// Optional: auto-expand a specific category folder on appear
    var expandCategory: DocumentCategory? = nil
    
    @State private var sections: [FolderSection] = []
    
    private func setupSections() {
        let identityDocs = store.allDocuments.filter { $0.category == .identity }
        let ticketDocs = store.allDocuments.filter { $0.category == .ticket }
        let bookingDocs = store.allDocuments.filter { $0.category == .booking }
        let othersDocs = store.allDocuments.filter { $0.category == .others }

        sections = [
            FolderSection(title: "Tickets", icon: "ticket", category: .ticket,
                          documents: ticketDocs.map { TripDocument(name: $0.name, type: $0.isPDF ? .pdf : .image) },
                          isExpanded: expandCategory == .ticket,
                          zIndex: 4, themeColor: .blue),
            
            FolderSection(title: "Bookings", icon: "calendar", category: .booking,
                          documents: bookingDocs.map { TripDocument(name: $0.name, type: $0.isPDF ? .pdf : .image) },
                          isExpanded: expandCategory == .booking,
                          zIndex: 3, themeColor: .green),
            
            FolderSection(title: "Identity", icon: "person.text.rectangle", category: .identity,
                          documents: identityDocs.map { TripDocument(name: $0.name, type: $0.isPDF ? .pdf : .image) },
                          isExpanded: expandCategory == .identity,
                          zIndex: 2, themeColor: .orange),
            
            FolderSection(title: "Others", icon: "document", category: .others,
                          documents: othersDocs.map { TripDocument(name: $0.name, type: $0.isPDF ? .pdf : .image) },
                          isExpanded: expandCategory == .identity,
                          zIndex: 2, themeColor: .gray),
        ]
    }
    
    @State private var showingAddAlert = false
    @State private var selectedSectionTitle = ""
    
    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                // Folder Stack
                VStack(spacing: 10) {
                    ForEach($sections) { $section in
                        FolderCard(section: $section) {
                            selectedSectionTitle = section.title
                            showingAddAlert = true
                        }
                        .zIndex(section.zIndex)
                    }
                }
            }
        }
        .onAppear {
            setupSections()
        }
        .alert("Add Document", isPresented: $showingAddAlert) {
            Button("Camera") { addMockDocument() }
            Button("Files") { addMockDocument() }
            Button("Cancel", role: .cancel) {}
        } message: {
            Text("Add a document to \(selectedSectionTitle)")
        }
    }
    
    // MARK: - Helpers
    
    private func addMockDocument() {
        guard let index = sections.firstIndex(where: { $0.title == selectedSectionTitle }) else { return }
        let newDoc = TripDocument(name: "document_\(sections[index].documents.count + 1).pdf", type: .pdf)
        withAnimation {
            sections[index].documents.append(newDoc)
            sections[index].isExpanded = true
        }
    }
}

// MARK: - Preview

#Preview {
    TripDocumentsView(store: .init())
}
