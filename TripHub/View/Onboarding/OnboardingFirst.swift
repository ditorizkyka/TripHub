//
//  OnboardingFirst.swift
//  TripHub
//
//  Created by Andito Rizkyka Rianto on 13/04/26.
//

import SwiftUI

struct OnboardingFirst: View {
    var body: some View {
        ZStack(alignment: .top) {
            Color(Color.appBackground)
                .ignoresSafeArea()

            // 2. IMAGE BACKGROUND (Hanya di atas dengan Gradient)
            Image("bg-3") // Pastikan nama sesuai di Assets
                .resizable()
                .frame(height: 450) // Atur tinggi area gambar yang diinginkan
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
                
            // TESK ONBOARDING 1
            VStack {
                
                VStack {
                    Text("No more digging through your bags")
                        .font(.title)
                        .bold()
                        .multilineTextAlignment(.center)
                        .padding()
                        
                    Text("Keep all your essential travel documents in one secure, organized place. Say goodbye to the panic of searching for your passport or boarding pass.")
                        .font(.body)
                        .foregroundStyle(.secondary)
                        .multilineTextAlignment(.center)
                }
                .padding(.vertical, 28)
                .padding(.horizontal,15)
//                .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 28, style: .continuous))
                
                
                    
                Spacer()
                    
                HStack {
                    Spacer()
                    NavigationLink(destination: OnboardingSecond()) {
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
        .navigationBarBackButtonHidden(true)
    }
}

#Preview {
    NavigationStack {
        OnboardingFirst()
    }
}
