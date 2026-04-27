//
//  OnboardingSecond.swift
//  TripHub
//
//  Created by Andito Rizkyka Rianto on 13/04/26.
//

import SwiftUI

struct OnboardingSecond: View {
    var body: some View {
        ZStack(alignment: .top) {
            Color(Color.appBackground)
                .ignoresSafeArea()

            // 2. IMAGE BACKGROUND (Hanya di atas dengan Gradient)
            Image("bg-2") // Pastikan nama sesuai di Assets
                .resizable()
                .frame(height: 450)   // Atur tinggi area gambar yang diinginkan
                .clipped()
                .mask(
                    LinearGradient(
                        gradient: Gradient(colors: [.black, .black, .black.opacity(0)]),
                        startPoint: .top,
                        endPoint: .bottom
                    )
                )
                .ignoresSafeArea(edges: .top) // Agar gambar masuk ke area status bar
                .opacity(1)

            LinearGradient(
                colors: [
                    .clear,
                    Color(Color.appBackground).opacity(0.35),
                    Color(Color.appBackground).opacity(0.92)
                ],
                startPoint: .top,
                endPoint: .bottom
            )
            .ignoresSafeArea()
                
            // TESK ONBOARDING 2
            VStack {
                
                VStack {
                    Text("Organized for every journey")
                        .font(.title)
                        .bold()
                        .multilineTextAlignment(.center)
                        .padding()
                    
                    
                    Text("Whether it's visas, hotel bookings, or insurance your documents are automatically categorized and ready to be accessed in seconds.")
                        .font(.body)
                        .foregroundStyle(.secondary)
                        .multilineTextAlignment(.center)
                }
                .padding(.vertical, 28)
                .padding(.horizontal,15)
//                ./*background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 28, style: .continuous))*/
                    
                Spacer()
                    
                HStack {
                    Spacer()
                    NavigationLink(destination: OnboardingThird()) {
                        Image(systemName: "chevron.right")
                            .font(.title)
                            .fontWeight(.semibold)
                    }
                    .frame(width: 75, height: 75)
                    .background(.blue)
                    .foregroundStyle(.white)
                    .clipShape(Circle())
                }
            }
            .padding(.top, 370)
            .padding(.vertical, 70)
            .padding(.horizontal, 20)
            Spacer()
        }
        .ignoresSafeArea()
    }
}

#Preview {
    NavigationStack {
        OnboardingSecond()
    }
}
