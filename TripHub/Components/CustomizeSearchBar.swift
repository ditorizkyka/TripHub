import SwiftUI

struct CustomizeSearchBar: View {
    @State private var searchText = ""

    var body: some View {
        HStack(spacing: 12) {
            // Kolom Pencarian Utama
            HStack {
                Image(systemName: "magnifyingglass")
                    .foregroundColor(.primary)
                    .font(.system(size: 20, weight: .light))
                
                TextField("Where can we take you?", text: $searchText)
                    .font(.custom("Helvetica", size: 17)) // Menggunakan Helvetica sesuai keinginanmu
            }
            .padding(.vertical, 15)
            .padding(.horizontal, 20)
            .background(Color(.secondarySystemBackground))
            .clipShape(Capsule()) // Membuat bentuk lonjong/capsule
//            .shadow(color: Color.black.opacity(0.1), radius: 10, x: 0, y: 5)
            
            // Tombol Filter
            Button(action: {
                print("Filter tapped")
            }) {
                Image(systemName: "line.3.horizontal.decrease.circle") // Atau icon slider custom
                    .font(.system(size: 28))
                    .foregroundColor(.primary)
            }
            .padding(10)
            .background(Color(.secondarySystemBackground))
            .clipShape(Circle())
            .shadow(color: Color.black.opacity(0.1), radius: 10, x: 0, y: 5)
        }
        .padding(.horizontal)
        .background(Color(UIColor.systemGray6).opacity(0.5)) // Background luar agar shadow terlihat
    }
}
