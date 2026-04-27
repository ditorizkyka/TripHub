import SwiftUI

struct CreateTripView: View {
    @State private var tripName: String = ""
    @State private var date: String = ""
    @State private var destinations: [String] = ["", ""] // Contoh untuk dua field awal
    
    var body: some View {
        ZStack {
            // Background luar (Hitam gelap)
            Color.black.opacity(0.9)
                .ignoresSafeArea()
            
            // Container Putih Utama
            VStack(spacing: 0) {
                 
                
                ScrollView {
                    VStack(alignment: .leading, spacing: 20) {
                        
                        Text("Create your Trip")
                            .font(.system(size: 28, weight: .bold))
                            .padding(.top, 10)
                        
                        // Section: Name Destination
                        VStack(alignment: .leading, spacing: 8) {
                            Text("Name Destination")
                                .font(.subheadline)
                            
                            TextField("", text: $tripName)
                                .padding()
                                .frame(height: 50)
                                .background(Color.gray.opacity(0.2))
                                .clipShape(Capsule())
                        }
                        
                        // Section: Date
                        VStack(alignment: .leading, spacing: 8) {
                            Text("Date")
                                .font(.subheadline)
                            
                            TextField("", text: $date)
                                .padding()
                                .frame(height: 50)
                                .background(Color.gray.opacity(0.2))
                                .clipShape(Capsule())
                        }
                        
                        // Section: Destination with "Add" button
                        VStack(alignment: .leading, spacing: 8) {
                            HStack {
                                Text("Destination")
                                    .font(.subheadline)
                                Spacer()
                                Button("Add Destination") {
                                    destinations.append("")
                                }
                                .font(.subheadline)
                                .foregroundColor(.blue)
                            }
                            
                            ForEach(0..<destinations.count, id: \.self) { index in
                                TextField("", text: $destinations[index])
                                    .padding()
                                    .frame(height: 50)
                                    .background(Color.gray.opacity(0.2))
                                    .clipShape(Capsule())
                            }
                        }
                        
                        // Section: Documents
                        VStack(alignment: .leading, spacing: 8) {
                            Text("Documents")
                                .font(.subheadline)
                            
                            RoundedRectangle(cornerRadius: 25)
                                .fill(Color.gray.opacity(0.2))
                                .frame(height: 250) // Area besar untuk upload/view dokumen
                        }
                        
                        // Bottom Button
                        Button(action: {
                            // Action simpan trip
                        }) {
                            Text("Create")
                                .fontWeight(.semibold)
                                .foregroundColor(.white)
                                .frame(maxWidth: .infinity)
                                .frame(height: 60)
                                .background(Color.gray) // Sesuaikan warna dengan desainmu
                                .clipShape(Capsule())
                        }
                        .padding(.top, 10)
                        
                    }
                    .padding(25)
                }
                .background(Color(.systemBackground))
              
                .ignoresSafeArea(edges: .bottom)
            }
        }
    }
}

#Preview {
    CreateTripView()
}
