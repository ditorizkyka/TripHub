import Foundation
import SwiftUI
import WidgetKit

// MARK: - Timeline Entry

struct CategoryEntry: TimelineEntry {
    let date: Date
    let title: String
    let subtitle: String
    let showOngoingLabel: Bool
}

// MARK: - Local Models

struct WidgetTripModel: Codable {
    let name: String
    let startDate: Date
    let endDate: Date
    let destinations: [WidgetDestinationModel]
}

struct WidgetDestinationModel: Codable {
    let name: String
    let startTime: Date
    let endTime: Date
}

private struct WidgetState {
    let title: String
    let subtitle: String
    let showOngoingLabel: Bool
}

private extension WidgetTripModel {
    func isOngoing(at date: Date, calendar: Calendar = .current) -> Bool {
        normalizedStart(in: calendar) <= date && normalizedEnd(in: calendar) >= date
    }

    func isUpcoming(at date: Date, calendar: Calendar = .current) -> Bool {
        normalizedStart(in: calendar) > date
    }

    func normalizedStart(in calendar: Calendar = .current) -> Date {
        calendar.startOfDay(for: startDate)
    }

    func normalizedEnd(in calendar: Calendar = .current) -> Date {
        let endOfDay = calendar.date(byAdding: .day, value: 1, to: calendar.startOfDay(for: endDate)) ?? endDate
        return endOfDay.addingTimeInterval(-1)
    }
}

// MARK: - Timeline Provider

struct CategoryProvider: TimelineProvider {
    func placeholder(in context: Context) -> CategoryEntry {
        CategoryEntry(
            date: Date(),
            title: "Bandung Trip",
            subtitle: "Access your trip documents",
            showOngoingLabel: true
        )
    }

    func getSnapshot(in context: Context, completion: @escaping (CategoryEntry) -> Void) {
        let state = widgetState(at: Date())
        completion(
            CategoryEntry(
                date: Date(),
                title: state.title,
                subtitle: state.subtitle,
                showOngoingLabel: state.showOngoingLabel
            )
        )
    }

    func getTimeline(in context: Context, completion: @escaping (Timeline<CategoryEntry>) -> Void) {
        let now = Date()
        let state = widgetState(at: now)
        let entry = CategoryEntry(
            date: now,
            title: state.title,
            subtitle: state.subtitle,
            showOngoingLabel: state.showOngoingLabel
        )

        // Refresh precisely at the next trip/destination boundary when possible.
        let fallback = Calendar.current.date(byAdding: .minute, value: 15, to: now) ?? now.addingTimeInterval(900)
        let nextUpdate = nextRelevantUpdateDate(after: now) ?? fallback
        let timeline = Timeline(entries: [entry], policy: .after(nextUpdate))
        completion(timeline)
    }

    private func widgetState(at now: Date) -> WidgetState {
        let trips = loadTrips()

        if let ongoingTrip = trips
            .sorted(by: { $0.normalizedStart() < $1.normalizedStart() })
            .first(where: { $0.isOngoing(at: now) }) {
            if let ongoingDestination = ongoingTrip.destinations
                .sorted(by: { $0.startTime < $1.startTime })
                .first(where: { $0.startTime <= now && $0.endTime >= now }) {
                return WidgetState(
                    title: ongoingDestination.name,
                    subtitle: "access your trip documents to \(ongoingTrip.name)",
                    showOngoingLabel: true
                )
            }

            return WidgetState(
                title: ongoingTrip.name,
                subtitle: "Access your trip documents",
                showOngoingLabel: true
            )
        }

        if let nextTrip = trips
            .filter({ $0.isUpcoming(at: now) })
            .sorted(by: { $0.normalizedStart() < $1.normalizedStart() })
            .first {
            return WidgetState(
                title: nextTrip.name,
                subtitle: "Access your trip documents",
                showOngoingLabel: false
            )
        }

        return WidgetState(
            title: "Trip Documents",
            subtitle: "Access your trip documents",
            showOngoingLabel: false
        )
    }

    private func nextRelevantUpdateDate(after now: Date) -> Date? {
        let trips = loadTrips()

        var candidates: [Date] = []
        for trip in trips {
            let tripStart = trip.normalizedStart()
            let tripEnd = trip.normalizedEnd()
            if tripStart > now { candidates.append(tripStart) }
            if tripEnd > now { candidates.append(tripEnd) }
            for destination in trip.destinations {
                if destination.startTime > now { candidates.append(destination.startTime) }
                if destination.endTime > now { candidates.append(destination.endTime) }
            }
        }

        return candidates.min()
    }

    private func loadTrips() -> [WidgetTripModel] {
        guard let groupURL = FileManager.default.containerURL(forSecurityApplicationGroupIdentifier: "group.com.triphub") else {
            return []
        }

        let tripsURL = groupURL.appendingPathComponent("trips.json")
        guard let data = try? Data(contentsOf: tripsURL) else { return [] }

        let decoder = JSONDecoder()
        decoder.dateDecodingStrategy = .iso8601
        return (try? decoder.decode([WidgetTripModel].self, from: data)) ?? []
    }
}

// MARK: - Category Item

struct WidgetCategoryItem: Identifiable {
    let id = UUID()
    let name: String
    let icon: String
    let color: Color
    let deepLink: URL
}

let widgetCategories: [WidgetCategoryItem] = [
    WidgetCategoryItem(
        name: "Ticket",
        icon: "airplane",
        color: .blue,
        deepLink: URL(string: "triphub://category/ticket")!
    ),
    WidgetCategoryItem(
        name: "Booking",
        icon: "house.fill",
        color: .green,
        deepLink: URL(string: "triphub://category/booking")!
    ),
    WidgetCategoryItem(
        name: "Identity",
        icon: "person.text.rectangle.fill",
        color: .orange,
        deepLink: URL(string: "triphub://category/identity")!
    ),
    WidgetCategoryItem(
        name: "Others",
        icon: "doc.text.fill",
        color: .gray,
        deepLink: URL(string: "triphub://category/others")!
    )
]

// MARK: - Widget View

struct TripHubWidgetView: View {
    var entry: CategoryEntry

    var body: some View {
        ZStack {
            // Background image
            Image("widgetBackground")  // name in Assets.xcassets
                .resizable()
                .scaledToFill()
                .clipped()
            
            // Optional dark overlay for readability
            Color.black.opacity(0.3)

            VStack(alignment: .leading, spacing: 0) {
                HStack {
                    VStack(alignment: .leading, spacing: 3) {
                        Text(entry.title)
                            .font(.headline)
                            .fontWeight(.bold)
                            .foregroundColor(.white)
                            .lineLimit(2)
                            .padding(.horizontal, 10)
                        
                        Text(entry.subtitle)
                            .font(.caption2)
                            .fontWeight(.semibold)
                            .foregroundStyle(.white.opacity(0.9))
                            .lineLimit(1)
                            .padding(.horizontal, 10)
                    }
                    Spacer()

                    if entry.showOngoingLabel {
                        HStack(alignment: .center, spacing: 5) {
                            Image(systemName: "record.circle.fill")
                                .font(.caption)
                                .foregroundStyle(.red)
                            Text("On Going")
                                .font(.caption2)
                                .foregroundStyle(.white)
                        }
                        .padding(.vertical, 8)
                        .padding(.horizontal, 10)
                        .background(.black)
                        .cornerRadius(20)
                    }
                }
                
                HStack {
                    ForEach(widgetCategories) { item in
                        Link(destination: item.deepLink) {
                            ZStack {
                                Circle()
                                    .fill(item.color)
                                    .frame(width: 60, height: 60)
                                
                                VStack(spacing: 4) {
                                    Image(systemName: item.icon)
                                        .font(.system(size: 24, weight: .bold))
                                        .foregroundColor(.white)
                                }
                            }
                        }
                        .frame(maxWidth: .infinity)
                    }
                }
                .padding(.vertical, 15)
            }
            .padding(.horizontal, 20)
        }
    }
}

struct TripHubWidget: Widget {
    let kind: String = "TripHubWidget"

    var body: some WidgetConfiguration {
        StaticConfiguration(kind: kind, provider: CategoryProvider()) { entry in
            TripHubWidgetView(entry: entry)
                .containerBackground(.clear, for: .widget)
        }
        .configurationDisplayName("Trip Documents")
        .description("Quick access.")
        .supportedFamilies([.systemMedium])
        .contentMarginsDisabled()
    }
}

// MARK: - Preview

#Preview(as: .systemMedium) {
    TripHubWidget()
} timeline: {
    CategoryEntry(
        date: Date(),
        title: "Braga",
        subtitle: "access your trip documents to Bandung Trip",
        showOngoingLabel: true
    )
}
