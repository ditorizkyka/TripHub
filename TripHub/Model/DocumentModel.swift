import Foundation

enum DocumentCategory: String, CaseIterable, Codable {
    case ticket = "Ticket"
    case booking = "Booking"
    case identity = "Identity"
    case others = "Others"
    
    /// System icon for each category
    var icon: String {
        switch self {
        case .ticket:   return "airplane"
        case .booking:  return "house.fill"
        case .identity: return "person.text.rectangle.fill"
        case .others:   return "doc.text.fill"
        }
    }
}

struct DocumentModel: Identifiable, Codable {
    let id: UUID
    var name: String
    var uploadDate: Date
    var size: Double // Dalam MB
    var category: DocumentCategory
    var fileName: String // Nama file di disk (e.g. "abc123.pdf")
    
    /// Resolves the full local URL from the TripHubFiles directory
    var localURL: URL? {
        guard !fileName.isEmpty else { return nil }
        let documentsDirectory = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask).first
        return documentsDirectory?.appendingPathComponent("TripHubFiles").appendingPathComponent(fileName)
    }
    
    /// Whether this document is a PDF based on file extension
    var isPDF: Bool {
        fileName.lowercased().hasSuffix(".pdf")
    }
    
    /// Whether this document is an image based on file extension
    var isImage: Bool {
        let ext = fileName.lowercased()
        return ext.hasSuffix(".jpg") || ext.hasSuffix(".jpeg") || ext.hasSuffix(".png") || ext.hasSuffix(".heic")
    }
    
    /// Format size for display
    var sizeString: String {
        if size >= 1.0 {
            return String(format: "%.1f MB", size)
        } else {
            return String(format: "%.0f KB", size * 1024)
        }
    }
    
    /// Format date for display
    var dateString: String {
        let formatter = DateFormatter()
        formatter.dateFormat = "dd/MM/yy"
        return formatter.string(from: uploadDate)
    }
    
    init(id: UUID = UUID(), name: String, uploadDate: Date = Date(), size: Double, category: DocumentCategory, fileName: String = "") {
        self.id = id
        self.name = name
        self.uploadDate = uploadDate
        self.size = size
        self.category = category
        self.fileName = fileName
    }
}
