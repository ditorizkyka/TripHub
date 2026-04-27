//
//  TripHubApp.swift
//  TripHub
//
//  Created by Andito Rizkyka Rianto on 10/04/26.
//

import SwiftUI

@main
struct TripHubApp: App {
    @State private var store = TripStore()
    @State private var deepLinkCategory: DocumentCategory? = nil
    @State private var selectedTab: Int = 0
    
    var body: some Scene {
        WindowGroup {
            ContentView(selectedTab: $selectedTab, deepLinkCategory: $deepLinkCategory)
                .environment(store)
                .onOpenURL { url in
                    handleDeepLink(url)
                }
        }
    }
    
    /// Handle widget deep links like triphub://category/ticket
    /// Navigates to Home tab where DocumentsTripView can be accessed with the category
    private func handleDeepLink(_ url: URL) {
        guard url.scheme == "triphub",
              url.host == "category",
              let categoryString = url.pathComponents.last,
              let category = DocumentCategory.allCases.first(where: {
                  $0.rawValue.lowercased() == categoryString.lowercased()
              }) else { return }
        
        deepLinkCategory = category
        selectedTab = 0 // Home tab — DocumentsTripView is accessible from here
    }
}
