//
//  QuickDocuments.swift
//  TripHub
//
//  Created by Andito Rizkyka Rianto on 13/04/26.
//

import SwiftUI
import PhotosUI

struct QuickStoreView: View {
    @Environment(TripStore.self) private var store
    @Environment(\.dismiss) private var dismiss
    @Environment(\.colorScheme) private var colorScheme
    @State private var vm = QuickStoreViewModel()
    @State private var showPDFPicker = false
    

        private var existingDestinations: [DestinationModel] {
            let trip = store.trips.first(where: { $0.name == vm.selectedTrip})
            
            if ((trip?.destinations) != nil)  {
                    return trip!.destinations
            }
            return []
        }
        
        private var existingDocuments: [DocumentModel] {
            if let destId = vm.selectedDestinationId {
                if let dest = existingDestinations.first(where: { $0.id == destId }) {
                    return dest.documents
                } else if let dest = vm.destinations.first(where: { $0.id == destId }) {
                    return dest.documents
                }
            } else if let tripName = vm.selectedTrip, let trip = store.trips.first(where: { $0.name == tripName }) {
                return trip.generalDocuments
            }
            return []
        }
    
    var body: some View {
        NavigationStack {
            ZStack {
                Color(Color.appBackground)
                    .ignoresSafeArea()
                
                ScrollView {
                    VStack(alignment: .leading, spacing: 25) {
                        Text("Upload your trip documents and destinations based on your preferences. Remember to double-check your arrival times for a smoother journey!")
                            .padding(.horizontal)
                            .foregroundStyle(.secondary)
                            .font(.body)
                        
                        // SECTION 1: TRIP INFO & SEARCH
                        tripInfoSection
                        
                        // SECTION 2: DATE PICKER
                        datePickerSection
                        
                        // SECTION 3: DESTINATION LIST
                        destinationSection
                        
                        // SECTION 4: DOCUMENT UPLOAD
                        documentUploadSection
                        
                        // SAVE BUTTON
                        saveButton
                    }
                    .padding(.vertical, 10)
                }
            }
            .navigationTitle("Quick Upload")
            .sheet(isPresented: $showPDFPicker) {
                DocumentPickerView { urls in
                    vm.addPDFs(urls)
                }
            }
        }
    }
    
    // --- COMPONENT SECTIONS ---
    
    private var tripInfoSection: some View {
        FormCard(title: "Trip Information") {
            VStack(alignment: .leading, spacing: 16) {
                Text("Select your main trip group")
                    .font(.body).foregroundColor(.secondary)
                
                TextField("Find or create a Trip", text: $vm.searchText)
                    .padding(12)
                    .background(Color(.systemGray6))
                    .cornerRadius(10)
                
                if !vm.searchText.isEmpty && vm.selectedTrip != vm.searchText {
                    suggestionList
                }
            }
        }
    }
    
    private var datePickerSection: some View {
        FormCard(title: "Date of Trip") {
            VStack(spacing: 15) {
                DatePicker("Start Date", selection: $vm.startDate, displayedComponents: .date)
                Divider()
                Toggle("Add Duration", isOn: $vm.isRangeEnabled.animation())
                if vm.isRangeEnabled {
                    durationStepper
                }
            }
        }
    }
    
    private var destinationSection: some View {
            FormCard(title: "Destination") {
                VStack(alignment: .leading, spacing: 15) {
                    
                    // 1. FORM INPUT DESTINASI BARU
                    VStack(spacing: 16) {
                        HStack {
                            Image(systemName: "mappin.circle.fill").foregroundColor(.blue)
                            TextField("City or Place Name", text: $vm.destinationName)
                                .font(.body)
                        }
                        .padding(10)
                        .background(Color(.systemGray6)).cornerRadius(8)
                        
                        VStack(alignment: .leading, spacing: 10) {
                            DatePicker("Start Time", selection: $vm.destinationStartDate, displayedComponents: [.date, .hourAndMinute])
                                .font(.caption)
                                .foregroundColor(.secondary)
                            
                            DatePicker("End Time  ", selection: $vm.destinationEndDate, displayedComponents: [.date, .hourAndMinute])
                                .font(.caption)
                                .foregroundColor(.secondary)
                        }
                        
                        Button(action: {
                            if !vm.destinationName.isEmpty {
                                let newDest = DestinationModel(name: vm.destinationName, date: vm.destinationStartDate, startTime: vm.destinationStartDate, endTime: vm.destinationEndDate)
                                vm.destinations.append(newDest)
                                vm.destinationName = ""
                            }
                        }) {
                            HStack {
                                Image(systemName: "plus")
                                Text("Add Destination")
                            }
                            .font(.body)
                            .frame(maxWidth: .infinity)
                            .padding(10)
                            .background(vm.destinationName.isEmpty ? Color(uiColor: .systemGray4) : Color.blue)
                            .foregroundColor(.white)
                            .cornerRadius(8)
                        }
                        .disabled(vm.destinationName.isEmpty)
                    }
                    
                    // 2. TAMPILKAN DESTINASI YANG SUDAH ADA (EXISTING) DARI DATABASE
                    if !existingDestinations.isEmpty {
                        Divider().padding(.vertical, 5)
                        Text("Already Saved in \(vm.selectedTrip ?? "")")
                            .font(.caption)
                            .fontWeight(.semibold)
                            .foregroundColor(.secondary)
                        
                        ForEach(existingDestinations) { item in
                            Button(action: {
                                if vm.selectedDestinationId == item.id {
                                    vm.selectedDestinationId = nil
                                } else {
                                    vm.selectedDestinationId = item.id
                                }
                            }) {
                                HStack(alignment: .top) {
                                    VStack(alignment: .leading, spacing: 4) {
                                        Text(item.name)
                                            .font(.body)
                                            .strikethrough(false) // Bisa dimodifikasi visualnya
                                        Text("\(item.startTime.formatted(date: .abbreviated, time: .shortened)) - \(item.endTime.formatted(date: .omitted, time: .shortened))")
                                            .font(.caption)
                                            .foregroundColor(.secondary)
                                    }
                                    Spacer()
                                    if vm.selectedDestinationId == item.id {
                                        Image(systemName: "checkmark.circle.fill")
                                            .foregroundColor(.blue)
                                    } else {
                                        Image(systemName: "circle")
                                            .foregroundColor(.secondary)
                                    }
                                }
                                .padding(10)
                                .background(vm.selectedDestinationId == item.id ? Color.blue.opacity(0.12) : Color(uiColor: .tertiarySystemFill))
                                .cornerRadius(10)
                            }
                            .buttonStyle(PlainButtonStyle())
                        }
                    }
                    
                    // 3. TAMPILKAN DESTINASI BARU YANG MAU DITAMBAHKAN SAAT INI (PENDING)
                    if !vm.destinations.isEmpty {
                        Divider().padding(.vertical, 5)
                        Text("New Destinations to Add")
                            .font(.caption)
                            .fontWeight(.semibold)
                            .foregroundColor(.blue)
                        
                        ForEach(vm.destinations) { item in
                            Button(action: {
                                if vm.selectedDestinationId == item.id {
                                    vm.selectedDestinationId = nil
                                } else {
                                    vm.selectedDestinationId = item.id
                                }
                            }) {
                                HStack(alignment: .top) {
                                    VStack(alignment: .leading, spacing: 4) {
                                        Text(item.name)
                                            .font(.body)
                                            .foregroundColor(vm.selectedDestinationId == item.id ? .blue : .primary)
                                        Text("\(item.startTime.formatted(date: .abbreviated, time: .shortened)) - \(item.endTime.formatted(date: .omitted, time: .shortened))")
                                            .font(.caption)
                                            .foregroundColor(.blue)
                                    }
                                    Spacer()
                                    
                                    if vm.selectedDestinationId == item.id {
                                        Image(systemName: "checkmark.circle.fill")
                                            .foregroundColor(.blue)
                                            .padding(.trailing, 4)
                                    }
                                    
                                    Button(action: {
                                        if vm.selectedDestinationId == item.id {
                                            vm.selectedDestinationId = nil
                                        }
                                        vm.destinations.removeAll(where: { $0.id == item.id })
                                    }) {
                                        Image(systemName: "xmark.circle.fill")
                                            .foregroundColor(.secondary)
                                    }
                                }
                                .padding(10)
                                .background(vm.selectedDestinationId == item.id ? Color.blue.opacity(0.18) : Color.blue.opacity(colorScheme == .dark ? 0.12 : 0.05))
                                .cornerRadius(10)
                            }
                            .buttonStyle(PlainButtonStyle())
                        }
                    }
                }
            }
        }
    
    private var documentUploadSection: some View {
        FormCard(title: "Documents") {
            VStack(alignment: .leading, spacing: 16) {
                Text("Upload your tickets, IDs, or bookings")
                    .font(.body).foregroundColor(.secondary)
                Text("Images are classified directly. PDFs keep their original file, and only a preview image is generated for auto-classification.")
                    .font(.caption)
                    .foregroundColor(.secondary)
                
                // Upload buttons row
                HStack(spacing: 12) {
                    PhotosPicker(selection: $vm.selectedItems, matching: .images) {
                        VStack(spacing: 6) {
                            Image(systemName: "photo.badge.plus")
                                .font(.title2)
                            Text("Images")
                                .font(.caption)
                        }
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 20)
                        .background(Color.blue.opacity(0.1))
                        .foregroundColor(.blue)
                        .overlay(
                            RoundedRectangle(cornerRadius: 12)
                                .stroke(Color.blue, style: StrokeStyle(lineWidth: 2, dash: [5]))
                        )
                    }
                    
                    Button {
                        showPDFPicker = true
                    } label: {
                        VStack(spacing: 6) {
                            Image(systemName: "doc.badge.plus")
                                .font(.title2)
                            Text("PDF Files")
                                .font(.caption)
                        }
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 20)
                            .background(Color.orange.opacity(0.1))
                            .foregroundColor(.orange)
                            .overlay(
                                RoundedRectangle(cornerRadius: 12)
                                    .stroke(Color.orange.opacity(colorScheme == .dark ? 0.8 : 1), style: StrokeStyle(lineWidth: 2, dash: [5]))
                            )
                    }
                }
                
                // Preview area
                if !existingDocuments.isEmpty {
                    VStack(alignment: .leading, spacing: 12) {
                        Text("Previously Stored Documents")
                            .font(.caption)
                            .fontWeight(.semibold)
                            .foregroundColor(.secondary)
                        
                        ForEach(existingDocuments) { doc in
                            HStack(spacing: 7) {
                                if doc.isImage {
                                    ZStack {
                                        RoundedRectangle(cornerRadius: 6)
                                            .fill(Color.blue.opacity(0.2))
                                            .frame(width: 40, height: 40)
                                        Image(systemName: "photo")
                                            .foregroundColor(.blue)
                                    }
                                } else {
                                    ZStack {
                                        RoundedRectangle(cornerRadius: 6)
                                            .fill(Color.orange.opacity(0.2))
                                            .frame(width: 40, height: 40)
                                        Image(systemName: "doc.fill")
                                            .foregroundColor(.orange)
                                    }
                                }
                                
                                VStack(alignment: .leading, spacing: 6) {
                                    Text(doc.name)
                                        .font(.caption)
                                        .foregroundColor(.primary)
                                    Text(doc.category.rawValue)
                                        .font(.caption2)
                                        .foregroundColor(.secondary)
                                }
                                Spacer()
                            }
                            .padding(.vertical, 4)
                            Divider()
                        }
                    }
                    .padding(.top, 8)
                }
                
                if vm.totalFileCount > 0 {
                    VStack(alignment: .leading, spacing: 12) {
                        Text("\(vm.totalFileCount) file(s) ready")
                            .font(.caption)
                            .fontWeight(.semibold)
                            .foregroundColor(.blue)

                        if vm.isClassifyingDocuments {
                            HStack(spacing: 8) {
                                ProgressView()
                                    .controlSize(.small)
                                Text("Auto-classifying documents...")
                                    .font(.caption)
                                    .foregroundColor(.secondary)
                            }
                        }
                        
                        ForEach($vm.pendingDocuments) { $doc in
                            HStack(spacing: 7) {
                                // Thumbnail
                                if doc.isImage, let img = doc.image {
                                    Image(uiImage: img)
                                        .resizable()
                                        .scaledToFill()
                                        .frame(width: 40, height: 40)
                                        .cornerRadius(6)
                                        .clipped()
                                } else {
                                    ZStack {
                                        RoundedRectangle(cornerRadius: 6)
                                            .fill(Color.orange.opacity(0.2))
                                            .frame(width: 40, height: 40)
                                        Image(systemName: "doc.fill")
                                            .foregroundColor(.orange)
                                    }
                                }
                                
                                VStack(alignment: .leading, spacing: 6) {
                                    TextField("File Name", text: $doc.name)
                                        .font(.caption)
                                        .textFieldStyle(RoundedBorderTextFieldStyle())
                                        .autocorrectionDisabled(true)

                                    if doc.isClassifying {
                                        HStack(spacing: 6) {
                                            ProgressView()
                                                .controlSize(.small)
                                            Text("Detecting category...")
                                                .font(.caption2)
                                                .foregroundColor(.secondary)
                                        }
                                    } else if let autoCategory = doc.autoDetectedCategory {
                                        Text(doc.didUserOverrideCategory ? "Auto-detected \(autoCategory.rawValue), then manually adjusted." : "Auto-filled as \(autoCategory.rawValue).")
                                            .font(.caption2)
                                            .foregroundColor(.blue)
                                    } else if doc.classificationFailed {
                                        Text("Auto-classification unavailable. Please choose the category manually.")
                                            .font(.caption2)
                                            .foregroundColor(.orange)
                                    }
                                }
                                
                                Picker("Category", selection: Binding(
                                    get: { doc.category },
                                    set: { newValue in
                                        $doc.wrappedValue.category = newValue
                                        $doc.wrappedValue.didUserOverrideCategory = true
                                    }
                                )) {
                                    ForEach(DocumentCategory.allCases, id: \.self) { cat in
                                        Text(cat.rawValue).tag(cat)
                                            .font(.caption)
                                    }
                                }
                                .pickerStyle(.menu)
                                .scaleEffect(0.9, anchor: .leading)
                                
                                Button {
                                    vm.pendingDocuments.removeAll { $0.id == doc.id }
                                } label: {
                                    Image(systemName: "trash.circle.fill")
                                        .font(.title)
                                        .foregroundColor(.red.opacity(0.8))
                                        .padding(4)
                                }
                            }
                            .padding(.vertical, 4)
                            Divider()
                        }
                    }
                    .padding(.top, 8)
                }
            }
        }
    }
    
    private var saveButton: some View {
        Button(action: {
            vm.saveTrip(to: store)
            dismiss()
        }) {
            HStack {
                if vm.isSaving || vm.isClassifyingDocuments {
                    ProgressView()
                        .tint(.white)
                    Text(vm.isSaving ? "Saving..." : "Classifying...")
                        .font(.custom("Helvetica-Bold", size: 18))
                } else {
                    Text("Complete Upload")
                        .font(.custom("Helvetica-Bold", size: 18))
                }
            }
            .foregroundColor(.white)
            .frame(maxWidth: .infinity)
            .padding()
            .background(vm.canSave ? Color.blue : Color(uiColor: .systemGray4))
            .cornerRadius(12)
            .padding(.horizontal)
        }
        .disabled(!vm.canSave || vm.isSaving)
    }

    // --- HELPERS ---
    
    private var suggestionList: some View {
            VStack(alignment: .leading, spacing: 10) {
                Divider()
                // Show existing trips from store
                let existingNames = store.trips.map { $0.name }
                let filtered = existingNames.filter { $0.lowercased().contains(vm.searchText.lowercased()) }
                
                ForEach(filtered, id: \.self) { tripName in
                    Button(action: {
                        // 1. Cari data Trip aslinya dari store berdasarkan nama
                        
                        if let actualTrip = store.trips.first(where: { $0.name == tripName }) {
                            // 2. Update teks pencarian
                            vm.searchText = actualTrip.name
                            vm.selectedTrip = actualTrip.name
                            
                            // 3. Update Start Date agar kalender otomatis berubah
                            vm.startDate = actualTrip.startDate
                            
                            // 4. Kalkulasi selisih hari untuk mengupdate durasi (opsional tapi disarankan)
                            let days = Calendar.current.dateComponents([.day], from: actualTrip.startDate, to: actualTrip.endDate).day ?? 0
                            if days > 0 {
                                vm.isRangeEnabled = true
                                vm.durationDays = days
                            } else {
                                vm.isRangeEnabled = false
                                vm.durationDays = 1
                            }
                        } else {
                            // Fallback jika tidak ketemu (seharusnya selalu ketemu)
                            vm.searchText = tripName
                            vm.selectedTrip = tripName
                        }
                    }) {
                        HStack {
                            Image(systemName: "clock.arrow.2.circlepath")
                            Text(tripName).font(.custom("Helvetica", size: 15))
                            Spacer()
                            Text("Update Existing").font(.caption2).foregroundColor(.blue)
                            Image(systemName: "arrow.up.left").font(.caption2)
                        }
                        .foregroundColor(.primary).padding(.vertical, 5)
                    }
                }
                
                if filtered.isEmpty {
                    HStack {
                        Image(systemName: "plus.circle.fill")
                            .foregroundColor(.green)
                        Text("Will create new trip: \"\(vm.searchText)\"")
                            .font(.caption)
                            .foregroundColor(.secondary)
                    }
                    .padding(.vertical, 5)
                }
            }
        }
    
    private var durationStepper: some View {
        VStack(alignment: .leading, spacing: 8) {
            Divider()
            Stepper("\(vm.durationDays) Days", value: $vm.durationDays, in: 1...30)
                .font(.custom("Helvetica-Bold", size: 16)).foregroundColor(.blue)
            Text("Back on: \(vm.endDate.formatted(date: .abbreviated, time: .omitted))")
                .font(.caption).foregroundColor(.secondary)
        }
        .padding(.top, 5)
    }
}

// Komponen Container untuk tiap Section agar punya gaya kartu (Card Style)
struct FormCard<Content: View>: View {
    @Environment(\.colorScheme) private var colorScheme
    let title: String
    let content: Content
    
    init(title: String, @ViewBuilder content: () -> Content) {
        self.title = title
        self.content = content()
    }
    
    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text(title)
                .font(.title2)
                .fontWeight(.semibold)
                .foregroundColor(.primary)
                .padding(.leading, 5)
            
            VStack {
                content
            }
            .padding()
            .background(Color(uiColor: .secondarySystemBackground))
            .cornerRadius(15)
            .overlay(
                RoundedRectangle(cornerRadius: 15, style: .continuous)
                    .stroke(Color.primary.opacity(colorScheme == .dark ? 0.08 : 0.03), lineWidth: 1)
            )
            .shadow(color: colorScheme == .dark ? .clear : .black.opacity(0.05), radius: 8, x: 0, y: 4)
        }
        .padding(.horizontal)
    }
}

#Preview {
    QuickStoreView()
        .environment(TripStore())
}
