import SwiftUI
import PhotosUI
import UIKit

struct PendingDocument: Identifiable {
    let id = UUID()
    var isImage: Bool
    var image: UIImage?
    var pdfURL: URL?
    var name: String
    var category: DocumentCategory = .others
    var isClassifying = false
    var classificationFailed = false
    var autoDetectedCategory: DocumentCategory?
    var autoDetectedConfidence: Double?
    var didUserOverrideCategory = false
}

@MainActor
@Observable
class QuickStoreViewModel {
    // Data Trip & Destinations
    var searchText: String = ""
    var selectedTrip: String? = nil
    var startDate = Date()
    var isRangeEnabled = false
    var durationDays = 1
    
    var destinationName: String = ""
    var destinations: [DestinationModel] = []
    var destinationStartDate = Date()
    var destinationEndDate = Date()
    var selectedDestinationId: UUID? = nil
    
    // UI State untuk Images dari picker
    var selectedItems: [PhotosPickerItem] = [] {
        didSet {
            guard !selectedItems.isEmpty else { return }
            let itemsToProcess = selectedItems
            DispatchQueue.main.async {
                self.selectedItems = []
            }
            loadImages(itemsToProcess)
        }
    }
    
    // UI State untuk semua Documents
    var pendingDocuments: [PendingDocument] = []
    
    // Save state
    var isSaving = false
    var showSaveSuccess = false

    var endDate: Date {
        Calendar.current.date(byAdding: .day, value: durationDays, to: startDate) ?? startDate
    }
    
    /// Whether the form has minimum required data (trip name + at least 1 document)
    var canSave: Bool {
        !searchText.trimmingCharacters(in: .whitespaces).isEmpty && totalFileCount > 0 && !isClassifyingDocuments
    }
    
    /// Total count of selected files
    var totalFileCount: Int {
        pendingDocuments.count
    }

    var isClassifyingDocuments: Bool {
        pendingDocuments.contains { $0.isClassifying }
    }

    // --- LOGIC ---

    private func loadImages(_ items: [PhotosPickerItem]) {
        for item in items {
            item.loadTransferable(type: Data.self) { [weak self] result in
                Task { @MainActor [weak self] in
                    guard let self else { return }

                    switch result {
                    case .success(let data):
                        if let data = data, let image = UIImage(data: data) {
                            let docName = "Image_\(self.pendingDocuments.count + 1)"
                            let newDoc = PendingDocument(
                                isImage: true,
                                image: image,
                                pdfURL: nil,
                                name: docName,
                                isClassifying: true
                            )
                            self.pendingDocuments.append(newDoc)
                            self.classifyPendingDocument(id: newDoc.id, image: image, documentURL: nil)
                        }
                    case .failure(let error):
                        print("Error loading image: \(error)")
                    }
                }
            }
        }
    }
    
    func addPDFs(_ urls: [URL]) {
        for url in urls {
            let docName = url.lastPathComponent.isEmpty ? "Doc_\(pendingDocuments.count + 1)" : url.lastPathComponent
            let newDoc = PendingDocument(
                isImage: false,
                image: nil,
                pdfURL: url,
                name: docName,
                isClassifying: true
            )
            pendingDocuments.append(newDoc)
            classifyPendingDocument(id: newDoc.id, image: nil, documentURL: url)
        }
    }

    private func classifyPendingDocument(id: UUID, image: UIImage?, documentURL: URL?) {
        Task {
            let result: DocumentClassificationResult?

            if let image {
                result = await DocumentClassificationService.shared.classify(image: image)
            } else if let documentURL {
                result = await DocumentClassificationService.shared.classify(documentAt: documentURL)
            } else {
                result = nil
            }

            await MainActor.run {
                guard let index = self.pendingDocuments.firstIndex(where: { $0.id == id }) else { return }

                self.pendingDocuments[index].isClassifying = false
                self.pendingDocuments[index].classificationFailed = (result == nil)

                guard let result else { return }

                self.pendingDocuments[index].autoDetectedCategory = result.category
                self.pendingDocuments[index].autoDetectedConfidence = result.confidence

                if !self.pendingDocuments[index].didUserOverrideCategory {
                    self.pendingDocuments[index].category = result.category
                }
            }
        }
    }
    
    /// Build and save a TripModel with all data to the store
    func saveTrip(to store: TripStore) {
        isSaving = true
        
        let tripName = selectedTrip ?? searchText.trimmingCharacters(in: .whitespaces)
        let actualEndDate: Date = isRangeEnabled ? endDate : startDate
        
        // 1. Build document models from pending documents
        var newDocuments: [DocumentModel] = []
        
        for (index, pendingDoc) in pendingDocuments.enumerated() {
            let fileExt = pendingDoc.isImage ? "jpg" : "pdf"
            let fileName = "\(UUID().uuidString).\(fileExt)"
            let finalName = pendingDoc.name.isEmpty ? "\(tripName)_doc_\(index + 1).\(fileExt)" : pendingDoc.name
            
            var fileData: Data? = nil
            
            if pendingDoc.isImage, let image = pendingDoc.image {
                fileData = image.jpegData(compressionQuality: 0.8)
            } else if let pdfURL = pendingDoc.pdfURL {
                fileData = try? Data(contentsOf: pdfURL)
            }
            
            if let data = fileData {
                let sizeMB = Double(data.count) / (1024.0 * 1024.0)
                store.saveFileToDisk(data: data, fileName: fileName)
                
                let doc = DocumentModel(
                    name: finalName,
                    uploadDate: Date(),
                    size: sizeMB,
                    category: pendingDoc.category,
                    fileName: fileName
                )
                newDocuments.append(doc)
            }
        }
        
        // 2. Add to existing trip or create new trip
        if let existingIndex = store.trips.firstIndex(where: { $0.name.lowercased() == tripName.lowercased() }) {
            var existingTrip = store.trips[existingIndex]
            
            // Distribute documents
            if let destId = selectedDestinationId {
                if let destIndex = existingTrip.destinations.firstIndex(where: { $0.id == destId }) {
                    existingTrip.destinations[destIndex].documents.append(contentsOf: newDocuments)
                } else if let destIndex = destinations.firstIndex(where: { $0.id == destId }) {
                    destinations[destIndex].documents.append(contentsOf: newDocuments)
                } else {
                    existingTrip.generalDocuments.append(contentsOf: newDocuments)
                }
            } else {
                existingTrip.generalDocuments.append(contentsOf: newDocuments)
            }
            
            existingTrip.destinations.append(contentsOf: destinations)
            // Expand startDate if necessary (skipped per current implementation bounds)
            store.updateTrip(existingTrip)
        } else {
            // New trip
            if let destId = selectedDestinationId, let destIndex = destinations.firstIndex(where: { $0.id == destId }) {
                destinations[destIndex].documents.append(contentsOf: newDocuments)
                let trip = TripModel(
                    name: tripName,
                    startDate: startDate,
                    endDate: actualEndDate,
                    destinations: destinations,
                    generalDocuments: []
                )
                store.addTrip(trip)
            } else {
                let trip = TripModel(
                    name: tripName,
                    startDate: startDate,
                    endDate: actualEndDate,
                    destinations: destinations,
                    generalDocuments: newDocuments
                )
                store.addTrip(trip)
            }
        }
        
        // 3. Reset form
        resetForm()
        
        isSaving = false
        showSaveSuccess = true
    }
    
    /// Reset the form after saving
    func resetForm() {
        searchText = ""
        selectedTrip = nil
        startDate = Date()
        isRangeEnabled = false
        durationDays = 1
        destinationName = ""
        destinations = []
        destinationStartDate = Date()
        destinationEndDate = Date()
        selectedDestinationId = nil
        selectedItems = []
        pendingDocuments = []
    }
}
