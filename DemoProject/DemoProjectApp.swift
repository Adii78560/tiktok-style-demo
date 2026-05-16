//
//  DemoProjectApp.swift
//  DemoProject
//
//  Created by Aditya Rai on 16/05/26.
//

import SwiftUI

@main
struct DemoProjectApp: App {
    @StateObject private var likesStore = LikesStore()
    
    init() {
        // Force dark mode and customize appearance
        UIView.appearance().overrideUserInterfaceStyle = .dark
        UITabBar.appearance().backgroundColor = .black
        UITabBar.appearance().unselectedItemTintColor = .gray
    }
    
    var body: some Scene {
        WindowGroup {
            MainTabView()
                .environmentObject(likesStore)
                .preferredColorScheme(.dark)
        }
    }
}
