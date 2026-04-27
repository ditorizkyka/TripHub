import Foundation

struct TripModel: Identifiable, Codable {
    let id: UUID
    var name: String
    var startDate: Date
    var endDate: Date
    
    var destinations: [DestinationModel]
    var generalDocuments: [DocumentModel]
    var allDocuments: [DocumentModel] {
        let destinationDocs = destinations.flatMap { $0.documents }
        return generalDocuments + destinationDocs
    }
    
    init(id: UUID = UUID(), name: String, startDate: Date, endDate: Date, destinations: [DestinationModel] = [], generalDocuments: [DocumentModel] = []) {
        self.id = id
        self.name = name
        self.startDate = startDate
        self.endDate = endDate
        self.destinations = destinations
        self.generalDocuments = generalDocuments
    }

    func isOngoing(at date: Date, calendar: Calendar = .current) -> Bool {
        normalizedStart(in: calendar) <= date && normalizedEnd(in: calendar) >= date
    }

    func isUpcoming(at date: Date, calendar: Calendar = .current) -> Bool {
        normalizedStart(in: calendar) > date
    }

    func isPast(at date: Date, calendar: Calendar = .current) -> Bool {
        normalizedEnd(in: calendar) < date
    }

    func normalizedStart(in calendar: Calendar = .current) -> Date {
        calendar.startOfDay(for: startDate)
    }

    func normalizedEnd(in calendar: Calendar = .current) -> Date {
        let endOfDay = calendar.date(byAdding: .day, value: 1, to: calendar.startOfDay(for: endDate)) ?? endDate
        return endOfDay.addingTimeInterval(-1)
    }
}
