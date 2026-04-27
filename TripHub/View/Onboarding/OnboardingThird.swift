//
//  OnboardingThird.swift
//  TripHub
//
//  Created by Andito Rizkyka Rianto on 13/04/26.
//

import SwiftUI

struct OnboardingThird: View {
    @AppStorage("hasCompletedOnboarding") private var hasCompletedOnboarding: Bool = false
    
    var body: some View {
        ZStack(alignment: .top) {
            Color(Color.appBackground)
                .ignoresSafeArea()

            // 2. IMAGE BACKGROUND (Hanya di atas dengan Gradient)
            Image("bg-5") // Pastikan nama sesuai di Assets
                .resizable()
               .frame(maxWidth: .infinity)
                .frame(height: 450)  // Atur tinggi area gambar yang diinginkan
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
                
            // TESK ONBOARDING 3
            VStack {
                VStack {
                    Text("Travel with total confidence")
                        .font(.title)
                        .bold()
                        .multilineTextAlignment(.center)
                        .padding()
                    
                    
                    Text("Access your data anytime, even offline. Experience a seamless journey with everything you need right at your fingertips.")
                        .font(.body)
                        .foregroundStyle(.secondary)
                        .multilineTextAlignment(.center)
                }
                .padding(.vertical, 28)
                .padding(.horizontal,15)
            
                
                    
                Spacer()
                    
                HStack {
                    Spacer()
                    Button {
                        hasCompletedOnboarding = true
                    } label: {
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
        OnboardingThird()
    }
}
