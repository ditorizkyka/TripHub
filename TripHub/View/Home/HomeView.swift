import SwiftUI

struct HomeView: View {
    @Environment(TripStore.self) private var store
    @State private var searchText = ""
    @State private var showQuickStore = false
    @State private var navigateToDocTrip = false
    @State private var widgetCategory: DocumentCategory? = nil
    
    /// Deep link category from widget
    @Binding var deepLinkCategory: DocumentCategory?
    @Environment(\.colorScheme) var colorScheme
    
    
    
    /// Documents matching the search text from the ongoing/current trip
    private var searchedDocuments: [DocumentModel] {
        guard !searchText.isEmpty else { return [] }
        let currentTrip = store.ongoingTrip ?? store.trips.first
        guard let trip = currentTrip else { return [] }
        return trip.allDocuments.filter {
            $0.name.localizedCaseInsensitiveContains(searchText)
        }
    }
    
    var body: some View {
        NavigationStack {
            ZStack {
                // Main content
                ZStack(alignment: .top) {
                    // 1. BACKGROUND DASAR (Abu-abu)
                    Color(Color(.systemBackground))
                        .ignoresSafeArea()
                    let imageName = colorScheme == .dark ? "darkMode-bg" : "lightMode-bg"
                    // 2. IMAGE BACKGROUND (Hanya di atas dengan Gradient)
                    Image(imageName)
                        .resizable()
                        .scaledToFill()
                        .frame(height: 300)
                        .clipped()
                        .mask(
                            LinearGradient(
                                gradient: Gradient(colors: [.black, .black, .black.opacity(0)]),
                                startPoint: .top,
                                endPoint: .bottom
                            )
                        )
                        .ignoresSafeArea(edges: .top)
                        .opacity(0.4)

                    ScrollView {
                        VStack(spacing: 20) {
                            // Search Results (only when searching)
                            if !searchText.isEmpty {
                                searchResultsSection
                            } else {
                                // Section Your Trip
                                tripSection
                                
                                // Section Documents
                                documentsSection
                            }
                        }
                        .padding(.vertical, 5)
                        .padding(.horizontal)
                    }
                }
                .navigationTitle("Home")
                .searchable(text: $searchText, placement: .navigationBarDrawer(displayMode: .always), prompt: "Search your trip Documents")
                .navigationDestination(isPresented: $navigateToDocTrip) {
                    DocumentsTripView(initialCategory: widgetCategory)
                }
                
                // Floating Action Button for Quick Upload
                VStack {
                    Spacer()
                    HStack {
                        Spacer()
                        Button {
                            showQuickStore = true
                        } label: {
                            Image(systemName: "plus")
                                .font(.system(size: 24, weight: .bold))
                                .foregroundColor(.white)
                                .frame(width: 60, height: 60)
                                .background(
                                    LinearGradient(
                                        colors: [Color.blue, Color.blue.opacity(0.8)],
                                        startPoint: .topLeading,
                                        endPoint: .bottomTrailing
                                    )
                                )
                                .clipShape(Circle())
                                .shadow(color: Color.blue.opacity(0.4), radius: 8, x: 0, y: 4)
                        }
                        .padding(.trailing, 20)
                        .padding(.bottom, 20)
                    }
                }
            }
            .sheet(isPresented: $showQuickStore) {
                QuickStoreView()
            }
            .onAppear {
                handleDeepLinkIfNeeded()
            }
            .onChange(of: deepLinkCategory) { _, newValue in
                if newValue != nil {
                    handleDeepLinkIfNeeded()
                }
            }
        }
    }
    
    // MARK: - Deep Link Handler
    
    private func handleDeepLinkIfNeeded() {
        if let category = deepLinkCategory {
            widgetCategory = category
            deepLinkCategory = nil
            navigateToDocTrip = true
        }
    }
    
    // MARK: - Search Results
    
    private var searchResultsSection: some View {
        VStack(alignment: .leading, spacing: 15) {
            let currentTrip = store.ongoingTrip ?? store.trips.first
            Text("Results in \"\(currentTrip?.name ?? "Trip")\"")
                .font(.system(size: 18, weight: .semibold))
                .foregroundColor(.secondary)
            
            if searchedDocuments.isEmpty {
                VStack(spacing: 12) {
                    Image(systemName: "magnifyingglass")
                        .font(.system(size: 40))
                        .foregroundColor(.gray.opacity(0.5))
                    Text("No documents matching \"\(searchText)\"")
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                }
                .frame(maxWidth: .infinity)
                .padding(.vertical, 40)
            } else {
                let columns = [
                    GridItem(.flexible(), spacing: 20),
                    GridItem(.flexible(), spacing: 20),
                    GridItem(.flexible(), spacing: 20)
                ]
                LazyVGrid(columns: columns, spacing: 20) {
                    ForEach(searchedDocuments) { doc in
                        DocumentGridItem(doc: doc)
                    }
                }
            }
        }
    }
    
    // MARK: - Trip Section
    
    private var tripSection: some View {
        VStack(alignment: .leading, spacing: 20) {
            Text("Your Trip")
                .font(.title2)
                .fontWeight(.semibold)
            
            if let ongoing = store.ongoingTrip {
                NavigationLink(destination: TripView(trip: ongoing)) {
                    ongoingTripCard(trip: ongoing)
                }
                .buttonStyle(PlainButtonStyle())
            } else if let firstTrip = store.trips.first {
                NavigationLink(destination: TripView(trip: firstTrip)) {
                    tripCard(trip: firstTrip, label: "Upcoming")
                }
                .buttonStyle(PlainButtonStyle())
            } else {
                emptyTripCard
            }
        }
    }
    
    // MARK: - Documents Section
    
    private var documentsSection: some View {
        VStack(alignment: .leading, spacing: 20) {
            HStack {
                Text("Trip Documents")
                    .font(.title2)
                    .fontWeight(.semibold)
                    
                Spacer()
                NavigationLink {
                    DocumentsTripView()
                } label: {
                    Text("View all")
                        .font(.headline)
                        .foregroundColor(Color.blue)
                }
            }
            
            if store.allDocuments.isEmpty {
                VStack(spacing: 12) {
                    Image(systemName: "doc.badge.plus")
                        .font(.system(size: 40))
                        .foregroundColor(.gray.opacity(0.5))
                    Text("No documents yet")
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                    Text("Tap the + button to upload your first document")
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
                .frame(maxWidth: .infinity)
                .padding(.vertical, 30)
            } else {
                TripDocumentsView(store: store)
            }
        }
    }
    
    // MARK: - Trip Cards
    
    private func ongoingTripCard(trip: TripModel) -> some View {
        ZStack(alignment: .leading) {
            Image("bg-2")
                .resizable()
                .clipped()
            
            Color.black.opacity(0.3)
            
            VStack(alignment: .leading, spacing: 5) {
                HStack {
                    Spacer()
                    HStack(alignment: .center, spacing: 5) {
                        Image(systemName: "record.circle.fill")
                            .font(.system(size: 8,))
                            .foregroundStyle(.red)
                        Text("On Going")
                            .font(.caption2)
                            .foregroundStyle(.white)  // ← adjust too
                        
                    }
                    .padding(10)
                    .background(.black)
                    .cornerRadius(20)
                }
                
                Spacer()
                Text("Your current Trip")
                    .font(.body)
                    .fontWeight(.regular)
                    .foregroundColor(.white)
                Text(trip.name)
                    .font(.title)
                    .fontWeight(.bold)
                    .foregroundColor(.white)
            }
            .padding(25)
        }
        .frame(maxWidth: .infinity)
        .frame(height: 160)
        .cornerRadius(20)
    }
    
    private func tripCard(trip: TripModel, label: String) -> some View {
        ZStack(alignment: .leading) {
            Image("bg-2")
                .resizable()
                .clipped()
            
            Color.black.opacity(0.3)
            
            VStack(alignment: .leading) {
                HStack {
                    Spacer()
                    Text(label)
                        .font(.body)
                        .fontWeight(.bold)
                        .padding(.horizontal, 16)
                        .padding(.vertical, 8)
                        .background(Color.blue)
                        .foregroundColor(.white)
                        .clipShape(Capsule())
                }
                Spacer()
                Text(trip.name)
                    .font(.title)
                    .fontWeight(.bold)
                    .foregroundColor(.white)
            }
            .padding(25)
        }
        .frame(maxWidth: .infinity)
        .frame(height: 160)
        .cornerRadius(20)
    }
    
    private var emptyTripCard: some View {
        VStack(spacing: 12) {
            Image(systemName: "airplane.circle")
                .font(.system(size: 40))
                .foregroundColor(.gray.opacity(0.5))
            Text("No trips yet")
                .font(.subheadline)
                .foregroundColor(.secondary)
            Text("Tap the + button to create your first trip")
                .font(.caption)
                .foregroundColor(.secondary)
        }
        .frame(maxWidth: .infinity)
        .frame(height: 160)
//        .background(Color(.systemGray6))
        .cornerRadius(20)
    }
}




#Preview {
    HomeView(deepLinkCategory: .constant(nil))
        .environment(TripStore())
}
