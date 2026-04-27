//
//  MainTabView.swift
//  TripHub
//
//  Created by Andito Rizkyka Rianto on 17/04/26.
//

import SwiftUI

struct MainTabView: View {
    @Binding var selectedTab: Int
    @Binding var deepLinkCategory: DocumentCategory?
    
    var body: some View {
        TabView(selection: $selectedTab) {
            HomeView(deepLinkCategory: $deepLinkCategory)
                .tabItem {
                    Label("Home", systemImage: "house")
                }
                .tag(0)
            
            TripListView()
                .tabItem {
                    Label("Trip", systemImage: "airplane.up.right")
                }
                .tag(1)
            
            DocumentsView(deepLinkCategory: .constant(nil))
                .tabItem {
                    Label("Documents", systemImage: "document.on.document")
                }
                .tag(2)
        }
    }
}

#Preview {
    MainTabView(selectedTab: .constant(0), deepLinkCategory: .constant(nil))
        .environment(TripStore())
}
