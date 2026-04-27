import SwiftUI
import QuickLookThumbnailing
import PDFKit
import UIKit

struct DocumentsExplore: View {
    @Environment(TripStore.self) private var store
    @State private var searchText = ""
    @State private var selectedCategory: DocumentCategory? = nil

    @Binding var deepLinkCategory: DocumentCategory?

    let columns = [
        GridItem(.flexible(), spacing: 20),
        GridItem(.flexible(), spacing: 20),
        GridItem(.flexible(), spacing: 20)
    ]

    var body: some View {
        VStack(spacing: 0) {
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 12) {
                    FilterChip(title: "All", isSelected: selectedCategory == nil) {
                        selectedCategory = nil
                    }

                    ForEach(DocumentCategory.allCases, id: \.self) { cat in
                        FilterChip(title: cat.rawValue, isSelected: selectedCategory == cat) {
                            selectedCategory = cat
                        }
                    }
                }
                .padding(.vertical, 12)
            }
            .background(Color(.systemBackground))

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
                    .padding(.vertical, 20)
                }
            }
        }
        .onAppear {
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

    var filteredDocs: [DocumentModel] {
        store.allDocuments.filter { doc in
            let matchSearch = searchText.isEmpty || doc.name.localizedCaseInsensitiveContains(searchText)
            let matchCat = selectedCategory == nil || doc.category == selectedCategory
            return matchSearch && matchCat
        }
    }
}

struct DocumentGridItem: View {
    @Environment(TripStore.self) private var store
    let doc: DocumentModel

    @State private var showMissingFileAlert = false
    @State var sizePreview : CGFloat = 120

    private var fileURL: URL {
        store.fileURL(for: doc.fileName)
    }

    private var fileExists: Bool {
        guard !doc.fileName.isEmpty else { return false }
        return FileManager.default.fileExists(atPath: fileURL.path)
    }

    var body: some View {
        Group {
            if fileExists {
                NavigationLink {
                    DocumentPreviewScreen(document: doc, fileURL: fileURL)
                } label: {
                    cardContent
                }
                .buttonStyle(.plain)
            } else {
                cardContent
                    .opacity(0.85)
                    .onTapGesture {
                        showMissingFileAlert = true
                    }
            }
        }
        .alert("Document unavailable", isPresented: $showMissingFileAlert) {
            Button("OK", role: .cancel) {}
        } message: {
            Text("This file can't be found on your device.")
        }
    }

    private var cardContent: some View {
        VStack(alignment: .center, spacing: 8) {
            DocumentThumbnailView(document: doc, fileURL: fileURL, sizePreview: sizePreview)
                .aspectRatio(1, contentMode: .fit)
                .shadow(color: .black.opacity(0.05), radius: 2, x: 0, y: 2)

            VStack(spacing: 2) {
                Text(doc.name)
                    .font(.system(size: 13, weight: .regular))
                    .lineLimit(2)
                    .multilineTextAlignment(.center)

                Text("\(doc.dateString) • \(doc.sizeString)")
                    .font(.system(size: 10))
                    .foregroundColor(.secondary)
            }
        }
        .contentShape(Rectangle())
    }
}

struct DocumentThumbnailView: View {
    let document: DocumentModel
    let fileURL: URL

    @State private var thumbnailImage: UIImage?
    @State private var isLoading = false
    @State var sizePreview : CGFloat = 120

    var body: some View {
        ZStack {
            RoundedRectangle(cornerRadius: 12)
                .fill(Color(.secondarySystemBackground))
                .frame(width: sizePreview, height: sizePreview, )

            if let thumbnailImage {
                Image(uiImage: thumbnailImage)
                    .resizable()
                    .scaledToFill()
                    .frame(width: sizePreview, height: sizePreview, )
                    .clipShape(RoundedRectangle(cornerRadius: 12))
            } else if isLoading {
                ProgressView()
                    .tint(.secondary)
            } else {
                Image(systemName: document.category.icon)
                    .font(.system(size: 38))
                    .foregroundColor(.gray)
            }
        }
        .clipShape(RoundedRectangle(cornerRadius: 12))
        .task(id: fileURL) {
            await loadThumbnailIfNeeded()
        }
    }

    private func loadThumbnailIfNeeded() async {
        guard thumbnailImage == nil else { return }
        guard FileManager.default.fileExists(atPath: fileURL.path) else { return }

        isLoading = true
        defer { isLoading = false }

        if document.isImage, let image = UIImage(contentsOfFile: fileURL.path) {
            thumbnailImage = image
            return
        }

        let request = QLThumbnailGenerator.Request(
            fileAt: fileURL,
            size: CGSize(width: 300, height: 300),
            scale: UIScreen.main.scale,
            representationTypes: .thumbnail
        )

        do {
            thumbnailImage = try await ThumbnailLoader.generateImage(for: request)
        } catch {
            // Keep icon fallback if thumbnail can't be generated.
        }
    }
}

private enum ThumbnailLoader {
    static func generateImage(for request: QLThumbnailGenerator.Request) async throws -> UIImage {
        try await withCheckedThrowingContinuation { continuation in
            QLThumbnailGenerator.shared.generateBestRepresentation(for: request) { representation, error in
                if let image = representation?.uiImage {
                    continuation.resume(returning: image)
                } else {
                    continuation.resume(throwing: error ?? NSError(domain: "ThumbnailError", code: -1))
                }
            }
        }
    }
}

struct DocumentPreviewScreen: View {
    let document: DocumentModel
    let fileURL: URL

    @Environment(\.dismiss) private var dismiss

    var body: some View {
        Group {
            if document.isPDF {
                PDFKitDocumentView(url: fileURL)
            } else if document.isImage, let image = UIImage(contentsOfFile: fileURL.path) {
                ZStack {
                    Color(.systemBackground).ignoresSafeArea()

                    Image(uiImage: image)
                        .resizable()
                        // Show full image proportionally to avoid cropped/over-zoomed previews.
                        .scaledToFit()
                        .frame(maxWidth: .infinity, maxHeight: .infinity)
                        .padding(12)
                }
            }
        }
        .navigationTitle(document.name)
        .navigationBarTitleDisplayMode(.inline)
        .navigationBarBackButtonHidden(true)
        .toolbar {
            ToolbarItem(placement: .topBarLeading) {
                Button {
                    dismiss()
                } label: {
                    Label("Back", systemImage: "chevron.left")
                }
            }
        }
        .background(Color(.systemBackground))
    }
}

struct PDFKitDocumentView: UIViewRepresentable {
    let url: URL

    func makeUIView(context: Context) -> PDFView {
        let view = PDFView()
        view.autoScales = false
        view.displayMode = .singlePageContinuous
        view.displayDirection = .vertical
        view.displaysPageBreaks = true
        view.displayBox = .cropBox
        view.backgroundColor = .systemBackground
        view.document = PDFDocument(url: url)
        return view
    }

    func updateUIView(_ uiView: PDFView, context: Context) {
        if uiView.document?.documentURL != url {
            uiView.document = PDFDocument(url: url)
        }

        DispatchQueue.main.async {
            let fitScale = uiView.scaleFactorForSizeToFit
            guard fitScale > 0 else { return }
            uiView.minScaleFactor = fitScale
            uiView.scaleFactor = fitScale
            uiView.maxScaleFactor = max(fitScale * 4, fitScale)
        }
    }
}

struct FilterChip: View {
    let title: String
    let isSelected: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Text(title)
                .font(.default)
                .fontWeight(isSelected ? .bold : .regular)
                .padding(.horizontal, 16)
                .padding(.vertical, 8)
                .background(isSelected ? Color.blue.opacity(0.2) : Color(.systemGray6))
                .foregroundColor(isSelected ? .blue : .primary)
                .clipShape(Capsule())
        }
    }
}

#Preview {
    DocumentsExplore(deepLinkCategory: .constant(nil))
        .environment(TripStore())
}
