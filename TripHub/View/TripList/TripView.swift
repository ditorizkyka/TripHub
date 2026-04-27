//
//  TripView.swift
//  TripHub
//
//  Created by Andito Rizkyka Rianto on 13/04/26.
//

import SwiftUI

struct TripView: View {
    @Environment(TripStore.self) private var store
    let trip: TripModel

    @Environment(\.dismiss) private var dismiss

    @State private var editMode: Bool = false
    @State private var editedTrip: TripModel? = nil
    @State private var activeAlert: ActiveAlert?

    /// Grid Layout: 3 Kolom
    let columns = [
        GridItem(.flexible(), spacing: 20),
        GridItem(.flexible(), spacing: 20),
        GridItem(.flexible(), spacing: 20)
    ]

    private var currentTrip: TripModel {
        store.trips.first(where: { $0.id == trip.id }) ?? trip
    }

    private var visibleDocuments: [DocumentModel] {
        editMode ? (editedTrip?.allDocuments ?? []) : currentTrip.allDocuments
    }

    private var visibleDestinations: [DestinationModel] {
        editMode ? (editedTrip?.destinations ?? []) : currentTrip.destinations
    }

    private enum ActiveAlert: Identifiable {
        case deleteTrip
        case saveChanges
        case deleteDocument(DocumentModel)
        case deleteDestination(DestinationModel)

        var id: String {
            switch self {
            case .deleteTrip:
                return "deleteTrip"
            case .saveChanges:
                return "saveChanges"
            case .deleteDocument(let document):
                return "deleteDocument-\(document.id.uuidString)"
            case .deleteDestination(let destination):
                return "deleteDestination-\(destination.id.uuidString)"
            }
        }
    }

    var body: some View {
        ZStack(alignment: .top) {
            // MARK : 1. BACKGROUND DASAR (Abu-abu)
            Color(.systemBackground)
                .ignoresSafeArea(edges: .top)

            // 2. IMAGE BACKGROUND (Hanya di atas dengan Gradient)
            Image("bg-3") // Pastikan nama sesuai di Assets
                .resizable()
                .frame(maxWidth: .infinity)
                .frame(height: 370) // Atur tinggi area gambar yang diinginkan
                .clipped()
                .mask(
                    LinearGradient(
                        gradient: Gradient(colors: [.black, .black, .black.opacity(0)]),
                        startPoint: .top,
                        endPoint: .bottom
                    )
                )
                .ignoresSafeArea(edges: .top) // Agar gambar masuk ke area status bar
                .opacity(0.9)
            ScrollView {
                VStack(alignment: .leading) { // Menyelaraskan konten di dalam ke kiri
                    HStack {
                        if editMode {
                            TextField("Trip Name", text: Binding(
                                get: { editedTrip?.name ?? "" },
                                set: { editedTrip?.name = $0 }
                            ))
                            .font(.title)
                            .fontWeight(.semibold)
                            .textFieldStyle(RoundedBorderTextFieldStyle())
                        } else {
                            Text(currentTrip.name)
                                .font(.title)
                                .fontWeight(.semibold)
                        }
                        Spacer()
                        Button {
                            if editMode {
                                editMode = false
                                editedTrip = nil
                            } else {
                                editedTrip = currentTrip
                                editMode = true
                            }
                        } label: {
                            Image(systemName: editMode ? "xmark.circle.fill" : "pencil")
                                .font(.title)
                                .foregroundColor(editMode ? .red : .blue)
                        }
                    }
                    HStack {
                        HStack {
                            Text("7 Tickets")
                                .font(.caption)
                                .fontWeight(.semibold)
                                .padding(.horizontal, 10)
                                .padding(.vertical, 5)
                                .background( Color.blue.opacity(0.2) )
                                .foregroundColor(.blue )
                                .clipShape(Capsule())
                            Text("7 Bookings")
                                .font(.caption)
                                .fontWeight(.semibold)
                                .padding(.horizontal, 10)
                                .padding(.vertical, 5)
                                .background( Color.orange.opacity(0.2) )
                                .foregroundColor(.orange )
                                .clipShape(Capsule())
                            
                            Text("7 Identity")
                                .font(.caption)
                                .fontWeight(.semibold)
                                .padding(.horizontal, 10)
                                .padding(.vertical, 5)
                                .background( Color.green.opacity(0.2) )
                                .foregroundColor(.green )
                                .clipShape(Capsule())
                        }
                        
//                        if isOngoing {
//                            Text("On Going")
//                                .font(.caption)
//                                .fontWeight(.bold)
//                                .padding(.horizontal, 16)
//                                .padding(.vertical, 8)
//                                
//                                .foregroundColor(.white)
//                                .clipShape(Capsule())
//                        }
                    }
                    
                    // All Documents Section
                    if !visibleDocuments.isEmpty {
                        VStack(alignment: .leading, spacing: 15) {
                            Text("All Documents Trip")
                                .font(.custom("Helvetica-Bold", size: 16))
                                .foregroundColor(.secondary)
                                .padding(.leading, 5)
                            
                            ScrollView {
                                LazyVGrid(columns: columns, spacing: 25) {
                                    ForEach(visibleDocuments) { doc in
                                        ZStack(alignment: .topTrailing) {
                                            DocumentGridItem(doc: doc, sizePreview: 90)
                                            
                                            if editMode {
                                                Button {
                                                    activeAlert = .deleteDocument(doc)
                                                } label: {
                                                    Image(systemName: "minus.circle.fill")
                                                        .foregroundColor(.red)
                                                        .background(Circle().fill(Color(.systemBackground)))
                                                        .offset(x: 10, y: -10)
                                                }
                                            }
                                        }
                                    }
                                }
                                .padding()
                            }
                            .padding()
                            .background(Color(.secondarySystemBackground))
                            .cornerRadius(15)
                            .shadow(color: .black.opacity(0.05), radius: 8, x: 0, y: 4)
                        }
                        .padding(.vertical)
                    }
                    
                    // Destinations Section
                    VStack(alignment: .leading, spacing: 15) {
                        HStack {
                            Text("Destination")
                                .font(.title2)
                                .foregroundColor(.primary)
                                .fontWeight(.semibold)
                                
                            Spacer()
                        }
                        
                        if visibleDestinations.isEmpty {
                            HStack {
                                Spacer()
                                Text("No destinations added yet")
                                    .font(.body)
                                    .foregroundColor(.secondary)
                                    .padding()
                                Spacer()
                            }
                        } else {
                            ScrollView {
                                VStack(spacing: 12) {
                                    ForEach(Array(visibleDestinations.enumerated()), id: \.element.id) { index, item in
                                        DestinationCard(editMode: editMode, destination: item, isCompleted: index < 2) {
                                            activeAlert = .deleteDestination(item)
                                        }
                                    }
                                }
                            }
                        }
                    }
                    .padding(.vertical,20)
                    
                    if editMode {
                        ButtonApp(
                            titleButton: "Save Changes",
                            colorButton: .blue,
                            action: {
                                activeAlert = .saveChanges
                            }
                        )
                    } else {
                        ButtonApp(titleButton: "Delete Trip", colorButton: .red) {
                            activeAlert = .deleteTrip
                        }
                    }
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(.horizontal)
                .padding(.top, 300)
            }
        }
        .alert(item: $activeAlert) { alert in
            switch alert {
            case .deleteTrip:
                return Alert(
                    title: Text("Delete Trip?"),
                    message: Text("This will permanently remove \(currentTrip.name) and all its documents."),
                    primaryButton: .destructive(Text("Delete")) {
                        store.deleteTrip(currentTrip.id)
                        dismiss()
                    },
                    secondaryButton: .cancel()
                )
            case .saveChanges:
                return Alert(
                    title: Text("Save Changes?"),
                    message: Text("Your edits to trip, destinations, and documents will be applied."),
                    primaryButton: .default(Text("Save")) {
                        if let et = editedTrip {
                            store.updateTrip(et)
                        }
                        editMode = false
                        editedTrip = nil
                    },
                    secondaryButton: .cancel()
                )
            case .deleteDocument(let document):
                return Alert(
                    title: Text("Delete Document?"),
                    message: Text("\"\(document.name)\" will be removed from this trip when you save changes."),
                    primaryButton: .destructive(Text("Delete")) {
                        removeDocumentFromEditedTrip(document)
                    },
                    secondaryButton: .cancel()
                )
            case .deleteDestination(let destination):
                return Alert(
                    title: Text("Delete Destination?"),
                    message: Text("\"\(destination.name)\" and its linked documents will be removed when you save changes."),
                    primaryButton: .destructive(Text("Delete")) {
                        removeDestinationFromEditedTrip(destination)
                    },
                    secondaryButton: .cancel()
                )
            }
        }
    }

    private func removeDocumentFromEditedTrip(_ document: DocumentModel) {
        if let idx = editedTrip?.generalDocuments.firstIndex(where: { $0.id == document.id }) {
            editedTrip?.generalDocuments.remove(at: idx)
            return
        }

        for (destIndex, destination) in (editedTrip?.destinations ?? []).enumerated() {
            if let docIndex = destination.documents.firstIndex(where: { $0.id == document.id }) {
                editedTrip?.destinations[destIndex].documents.remove(at: docIndex)
                return
            }
        }
    }

    private func removeDestinationFromEditedTrip(_ destination: DestinationModel) {
        editedTrip?.destinations.removeAll(where: { $0.id == destination.id })
    }
}


struct DestinationCard: View {
    let editMode: Bool
    let destination: DestinationModel
    var isCompleted: Bool = false
    
    var onEdit: (() -> Void)? = nil
    var onDelete: (() -> Void)? = nil
    
    /// Format time for display
    private var timeString: String {
        let formatter = DateFormatter()
        formatter.dateFormat = "hh:mm a"
        let start = formatter.string(from: destination.startTime)
        let end = formatter.string(from: destination.endTime)
        return "\(start) - \(end)"
    }
    
    var body: some View {
        HStack(spacing: 15) {
            // Ikon Destinasi dengan Background Bulat
            ZStack {
                Circle()
                    .fill(isCompleted ? Color.blue.opacity(0.1) : Color(.tertiarySystemFill))
                    .frame(width: 45, height: 45)
                
                Image(systemName: "mappin.and.ellipse")
                    .foregroundColor(isCompleted ? .blue : .gray)
            }
            
            VStack(alignment: .leading, spacing: 4) {
                Text(destination.name)
                    .font(.custom("Helvetica-Bold", size: 16))
                    .foregroundColor(isCompleted ? .primary : .secondary)
                
                Text("\(destination.documents.count) documents")
                    .font(.custom("Helvetica", size: 13))
                    .foregroundColor(.secondary)
            }
            
            Spacer()
            
            if editMode {
                    // --- MODE EDIT AKTIF ---
                    HStack(spacing: 15) {
                        Button(action: {
                            onEdit?()
                        }) {
                            Image(systemName: "pencil.circle.fill")
                                .font(.title3)
                                .foregroundColor(.blue)
                        }
                        
                        Button(action: {
                            onDelete?()
                        }) {
                            Image(systemName: "trash.circle.fill")
                                .font(.title3)
                                .foregroundColor(.red)
                        }
                    }
                    .transition(.move(edge: .trailing).combined(with: .opacity))
                } else {
                    Text(timeString)
                        .font(.custom("Helvetica-Bold", size: 12))
                        .padding(.horizontal, 10)
                        .padding(.vertical, 5)
                        .background(isCompleted ? Color.blue.opacity(0.1) : Color.gray.opacity(0.1))
                        .foregroundColor(isCompleted ? .blue : .gray)
                        .cornerRadius(8)
                        .transition(.move(edge: .leading).combined(with: .opacity))
                }
            
        }
        .padding()
        .background(isCompleted ? Color(.secondarySystemBackground) : Color(.tertiarySystemBackground))
        .cornerRadius(20)
        .shadow(color: .black.opacity(isCompleted ? 0.05 : 0), radius: 5, x: 0, y: 2)
    }
}

#Preview {
    TripView(trip: TripModel(name: "Bandung Trip", startDate: Date(), endDate: Date().addingTimeInterval(86400 * 3)))
        .environment(TripStore())
}
