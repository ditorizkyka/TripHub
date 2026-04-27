//
//  TripCard.swift
//  TripHub
//
//  Created by Andito Rizkyka Rianto on 14/04/26.
//

import SwiftUI

struct TripCard: View {
    let trip: TripModel
    
    /// Format dates for display
    private var dateRangeString: String {
        let formatter = DateFormatter()
        formatter.dateFormat = "dd MMM"
        let start = formatter.string(from: trip.startDate)
        let end = formatter.string(from: trip.endDate)
        
        let yearFormatter = DateFormatter()
        yearFormatter.dateFormat = "yyyy"
        let year = yearFormatter.string(from: trip.startDate)
        
        return "\(start) - \(end) \(year)"
    }
    
    /// Check if trip is ongoing
    private var isOngoing: Bool {
        trip.isOngoing(at: Date())
    }
    
    var body: some View {
        ZStack {
            // 1. Gambar sebagai Background
            Image("bg-1") // Ganti dengan nama file di Assets
                .resizable()
                .frame(height: 190)
                .clipped() // Memastikan gambar tidak "tumpah" keluar dari sudut melengkung
            
            Color.black.opacity(0.1)
            VStack {
                Spacer()
                
                HStack {
                    VStack(alignment: .leading, spacing: 8) {
                        
                        
                        Text(trip.name)
                            .foregroundStyle(.primary)
                            .font(.headline)
                            .fontWeight(.semibold)
                        Text(dateRangeString)
                            .font(.caption)
                            .foregroundStyle(.gray)
                        HStack {
                            Text("7 Tickets")
                                .font(.caption2)
                                .fontWeight(.semibold)
                                .padding(.horizontal, 7)
                                .padding(.vertical, 3)
                                .background( Color.blueApp.opacity(0.2) )
                                .foregroundColor(.blueApp )
                                .clipShape(Capsule())
                            Text("7 Bookings")
                                .font(.caption2)
                                .fontWeight(.semibold)
                                .padding(.horizontal, 9)
                                .padding(.vertical, 5)
                                .background( Color.orange.opacity(0.2) )
                                .foregroundColor(.orange )
                                .clipShape(Capsule())
                            
                            Text("7 Identity")
                                .font(.caption2)
                                .fontWeight(.semibold)
                                .padding(.horizontal, 9)
                                .padding(.vertical, 5)
                                .background( Color.green.opacity(0.2) )
                                .foregroundColor(.green )
                                .clipShape(Capsule())
                        }
                       
                    }
                    Spacer()
                   
                    VStack(alignment: .center) {
                        Text("File")
                            .font(.caption)
                            .fontWeight(.regular)
                            .foregroundStyle(.secondary)
                        Text("\(trip.allDocuments.count)")
                            .font(.largeTitle)
                            .fontWeight(.bold)
                            .foregroundStyle(.blueApp)
                        
                    }
                    

                    
                    
                }
                .padding(.horizontal,20)
                .padding(.vertical,10)
                .frame(maxWidth: .infinity)
                .background(Color(.secondarySystemBackground))
                .cornerRadius(15)
                .padding(.horizontal,9)
                .padding(.vertical,9)
            }
        }
        .frame(maxWidth: .infinity)
        .frame(height: 190)
        .cornerRadius(20) // Corner radius utama untuk ZStack
    }
}

#Preview {
    TripCard(trip: TripModel(name: "Bandung Trip", startDate: Date(), endDate: Date().addingTimeInterval(86400 * 3)))
}
