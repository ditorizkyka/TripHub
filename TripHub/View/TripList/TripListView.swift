//
//  TripListView.swift
//  TripHub
//
//  Created by Andito Rizkyka Rianto on 13/04/26.
//

import SwiftUI

enum TripListFilter: String, CaseIterable {
    case all = "All"
    case upcoming = "Upcoming"
    case ongoing = "Ongoing"
}

struct TripListView: View {
    @Environment(TripStore.self) private var store
    @State private var selectedFilter: TripListFilter = .all
    
    /// Ongoing trips
    private var ongoingTrips: [TripModel] {
        let today = Date()
        return store.trips.filter { $0.isOngoing(at: today) }
    }
    
    /// Upcoming trips (start date is in the future)
    private var upcomingTrips: [TripModel] {
        let today = Date()
        return store.trips.filter { $0.isUpcoming(at: today) }
    }
    
    /// Past trips (end date is in the past)
    private var pastTrips: [TripModel] {
        let today = Date()
        return store.trips.filter { $0.isPast(at: today) }
    }
    
    var body: some View {
        NavigationStack {
            ZStack {
                Color(.systemBackground)
                    .ignoresSafeArea()
                
                if store.trips.isEmpty {
                    emptyState
                } else {
                    VStack(spacing: 0) {
                        // Filter Chips
                        ScrollView(.horizontal, showsIndicators: false) {
                            HStack(spacing: 12) {
                                ForEach(TripListFilter.allCases, id: \.self) { filter in
                                    FilterChip(title: filter.rawValue, isSelected: selectedFilter == filter) {
                                        selectedFilter = filter
                                    }
                                }
                            }
                            .padding(.horizontal)
                            .padding(.vertical, 12)
                        }
                        .background(Color(.systemBackground))
                        
                        ScrollView {
                            VStack(alignment: .leading, spacing: 25) {
                                // Ongoing Trips
                                if selectedFilter == .all || selectedFilter == .ongoing {
                                    if !ongoingTrips.isEmpty {
                                        tripSection(title: "On Going", trips: ongoingTrips, badge: "ACTIVE", badgeColor: .green)
                                    }
                                }
                                
                                // Upcoming Trips
                                if selectedFilter == .all || selectedFilter == .upcoming {
                                    if !upcomingTrips.isEmpty {
                                        tripSection(title: "Upcoming", trips: upcomingTrips, badge: "SOON", badgeColor: .blue)
                                    }
                                }
                                
                                // Past Trips (hidden unless All is selected)
                                if selectedFilter == .all {
                                    if !pastTrips.isEmpty {
                                        tripSection(title: "Past Trips", trips: pastTrips, badge: nil, badgeColor: .gray)
                                    }
                                }
                            }
                            .padding(.vertical, 10)
                        }
                    }
                }
            }
            .navigationTitle("Your Trip")
        }
    }
    
    // MARK: - Stats Row
    
    
    
    // MARK: - Trip Section
    
    private func tripSection(title: String, trips: [TripModel], badge: String?, badgeColor: Color) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text(title)
                    .font(.system(size: 20, weight: .semibold))
                if let badge = badge {
                    Text(badge)
                        .font(.system(size: 10, weight: .bold))
                        .padding(.horizontal, 8)
                        .padding(.vertical, 4)
                        .background(badgeColor.opacity(0.2))
                        .foregroundColor(badgeColor)
                        .clipShape(Capsule())
                }
                Spacer()
            }
            .padding(.horizontal, 20)
            
            ForEach(trips) { trip in
                NavigationLink(destination: TripView(trip: trip)) {
                    TripCard(trip: trip)
                }
                .buttonStyle(PlainButtonStyle())
            }
            .padding(.horizontal, 20)
        }
    }
    
    // MARK: - Empty State
    
    private var emptyState: some View {
        VStack(spacing: 20) {
            Image(systemName: "airplane.circle")
                .font(.system(size: 60))
                .foregroundColor(.gray.opacity(0.3))
            
            Text("No trips yet")
                .font(.title2)
                .fontWeight(.semibold)
                .foregroundColor(.secondary)
            
            Text("Create your first trip using the + button\non the Home screen")
                .font(.subheadline)
                .foregroundColor(.secondary)
                .multilineTextAlignment(.center)
        }
    }
}

// MARK: - Stat Card

struct StatCard: View {
    let icon: String
    let value: String
    let label: String
    let color: Color
    
    var body: some View {
        VStack(spacing: 8) {
            Image(systemName: icon)
                .font(.system(size: 20))
                .foregroundColor(color)
            
            Text(value)
                .font(.system(size: 22, weight: .bold))
                .foregroundColor(.primary)
            
            Text(label)
                .font(.system(size: 11))
                .foregroundColor(.secondary)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 16)
        .background(Color(.secondarySystemBackground))
        .cornerRadius(15)
        .shadow(color: .black.opacity(0.05), radius: 8, x: 0, y: 4)
    }
}

#Preview {
    TripListView()
        .environment(TripStore())
}
