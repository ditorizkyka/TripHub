//
//  ContentView.swift
//  TripHub
//
//  Created by Andito Rizkyka Rianto on 10/04/26.


import SwiftUI

struct ContentView: View {
    @AppStorage("hasCompletedOnboarding") private var hasCompletedOnboarding: Bool = false
    @Binding var selectedTab: Int
    @Binding var deepLinkCategory: DocumentCategory?
    
    var body: some View {
        if hasCompletedOnboarding {
            MainTabView(selectedTab: $selectedTab, deepLinkCategory: $deepLinkCategory)
        } else {
            NavigationStack {
                OnboardingFirst()
            }
        }
    }
}

#Preview {
    ContentView(selectedTab: .constant(0), deepLinkCategory: .constant(nil))
}
