import Foundation
import WidgetKit

/// TripStore — Single source of truth for all trip data.
/// Persists trips as JSON + document files in the app's Documents directory.
@Observable
class TripStore {
    
    // MARK: - Published Data
    
    private(set) var trips: [TripModel] = []
    
    // MARK: - Computed Properties
    
    /// The trip whose date range includes today
    var ongoingTrip: TripModel? {
        let today = Date()
        return trips.first { $0.isOngoing(at: today) }
    }
    
    /// All documents across all trips (general + destination-level)
    var allDocuments: [DocumentModel] {
        trips.flatMap { $0.allDocuments }
    }
    
    /// Documents filtered by category across all trips
    func documents(for category: DocumentCategory) -> [DocumentModel] {
        allDocuments.filter { $0.category == category }
    }
    
    // MARK: - File System
    
    private var documentsDirectory: URL {
        let defaultURL = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask).first!
        if let groupURL = FileManager.default.containerURL(forSecurityApplicationGroupIdentifier: "group.com.triphub") {
            // Optional migration
            let oldTrips = defaultURL.appendingPathComponent("trips.json")
            let newTrips = groupURL.appendingPathComponent("trips.json")
            if FileManager.default.fileExists(atPath: oldTrips.path) && !FileManager.default.fileExists(atPath: newTrips.path) {
                try? FileManager.default.copyItem(at: oldTrips, to: newTrips)
                
                // Also conditionally migrate files if needed, but for now just pointing to group URL is sufficient.
            }
            return groupURL
        }
        return defaultURL
    }
    
    private var tripsFileURL: URL {
        documentsDirectory.appendingPathComponent("trips.json")
    }
    
    private var filesDirectory: URL {
        let url = documentsDirectory.appendingPathComponent("TripHubFiles")
        if !FileManager.default.fileExists(atPath: url.path) {
            try? FileManager.default.createDirectory(at: url, withIntermediateDirectories: true)
        }
        return url
    }
    
    // MARK: - Init
    
    init() {
        load()
    }
    
    // MARK: - CRUD: Trips
    
    func addTrip(_ trip: TripModel) {
        trips.append(trip)
        save()
    }
    
    func updateTrip(_ trip: TripModel) {
        guard let index = trips.firstIndex(where: { $0.id == trip.id }) else { return }
        let existingTrip = trips[index]
        let newDocumentIDs = Set(trip.allDocuments.map(\.id))
        let removedDocuments = existingTrip.allDocuments.filter { !newDocumentIDs.contains($0.id) }

        for document in removedDocuments {
            deleteFileFromDisk(fileName: document.fileName)
        }

        trips[index] = trip
        save()
    }
    
    func deleteTrip(_ tripId: UUID) {
        guard let index = trips.firstIndex(where: { $0.id == tripId }) else { return }
        let trip = trips[index]
        
        // Delete all associated files from disk
        for doc in trip.allDocuments {
            deleteFileFromDisk(fileName: doc.fileName)
        }
        
        trips.remove(at: index)
        save()
    }
    
    // MARK: - CRUD: Documents
    
    /// Save a document file to disk and attach it to a trip (or one of its destinations)
    func addDocument(
        to tripId: UUID,
        destinationId: UUID? = nil,
        document: DocumentModel,
        fileData: Data
    ) {
        guard let tripIndex = trips.firstIndex(where: { $0.id == tripId }) else { return }
        
        // 1. Save file to disk
        saveFileToDisk(data: fileData, fileName: document.fileName)
        
        // 2. Attach to trip or destination
        if let destId = destinationId,
           let destIndex = trips[tripIndex].destinations.firstIndex(where: { $0.id == destId }) {
            trips[tripIndex].destinations[destIndex].documents.append(document)
        } else {
            trips[tripIndex].generalDocuments.append(document)
        }
        
        save()
    }
    
    /// Delete a document from a trip (removes both the model reference and the file)
    func deleteDocument(from tripId: UUID, documentId: UUID) {
        guard let tripIndex = trips.firstIndex(where: { $0.id == tripId }) else { return }
        
        // Check general documents
        if let docIndex = trips[tripIndex].generalDocuments.firstIndex(where: { $0.id == documentId }) {
            let doc = trips[tripIndex].generalDocuments[docIndex]
            deleteFileFromDisk(fileName: doc.fileName)
            trips[tripIndex].generalDocuments.remove(at: docIndex)
            save()
            return
        }
        
        // Check destination documents
        for destIndex in trips[tripIndex].destinations.indices {
            if let docIndex = trips[tripIndex].destinations[destIndex].documents.firstIndex(where: { $0.id == documentId }) {
                let doc = trips[tripIndex].destinations[destIndex].documents[docIndex]
                deleteFileFromDisk(fileName: doc.fileName)
                trips[tripIndex].destinations[destIndex].documents.remove(at: docIndex)
                save()
                return
            }
        }
    }
    
    // MARK: - CRUD: Destinations
    
    func addDestination(to tripId: UUID, destination: DestinationModel) {
        guard let tripIndex = trips.firstIndex(where: { $0.id == tripId }) else { return }
        trips[tripIndex].destinations.append(destination)
        save()
    }
    
    func deleteDestination(from tripId: UUID, destinationId: UUID) {
        guard let tripIndex = trips.firstIndex(where: { $0.id == tripId }) else { return }
        
        // Delete associated document files
        if let destIndex = trips[tripIndex].destinations.firstIndex(where: { $0.id == destinationId }) {
            for doc in trips[tripIndex].destinations[destIndex].documents {
                deleteFileFromDisk(fileName: doc.fileName)
            }
            trips[tripIndex].destinations.remove(at: destIndex)
            save()
        }
    }
    
    // MARK: - File I/O Helpers
    
    /// Save raw file data to the TripHubFiles directory
    func saveFileToDisk(data: Data, fileName: String) {
        let fileURL = filesDirectory.appendingPathComponent(fileName)
        do {
            try data.write(to: fileURL)
        } catch {
            print("❌ Failed to save file \(fileName): \(error)")
        }
    }
    
    /// Get the full URL of a stored file
    func fileURL(for fileName: String) -> URL {
        filesDirectory.appendingPathComponent(fileName)
    }
    
    /// Delete a file from the TripHubFiles directory
    private func deleteFileFromDisk(fileName: String) {
        guard !fileName.isEmpty else { return }
        let fileURL = filesDirectory.appendingPathComponent(fileName)
        try? FileManager.default.removeItem(at: fileURL)
    }
    
    // MARK: - Persistence (JSON)
    
    private func save() {
        do {
            let encoder = JSONEncoder()
            encoder.dateEncodingStrategy = .iso8601
            let data = try encoder.encode(trips)
            try data.write(to: tripsFileURL)
            WidgetCenter.shared.reloadTimelines(ofKind: "TripHubWidget")
        } catch {
            print("❌ Failed to save trips: \(error)")
        }
    }
    
    private func load() {
        guard FileManager.default.fileExists(atPath: tripsFileURL.path) else { return }
        do {
            let data = try Data(contentsOf: tripsFileURL)
            let decoder = JSONDecoder()
            decoder.dateDecodingStrategy = .iso8601
            trips = try decoder.decode([TripModel].self, from: data)
        } catch {
            print("❌ Failed to load trips: \(error)")
        }
    }
}
