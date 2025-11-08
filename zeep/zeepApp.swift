//
//  zeepApp.swift
//  zeep
//
//  Created by Arshia HajianTehrani on 6/11/25.
//

import SwiftUI
import SwiftData

@main
struct zeepApp: App {
    var sharedModelContainer: ModelContainer = {
        let schema = Schema([
            HealthSample.self,
            UserProfile.self,
            Insight.self,
            ActionPlan.self,
            DerivedFeature.self
        ])
        let modelConfiguration = ModelConfiguration(schema: schema, isStoredInMemoryOnly: false)

        do {
            return try ModelContainer(for: schema, configurations: [modelConfiguration])
        } catch {
            fatalError("Could not create ModelContainer: \(error)")
        }
    }()
    
    // Initialize authentication service
    @StateObject private var authService = AuthService()
    
    var body: some Scene {
        WindowGroup {
            Group {
                if authService.isAuthenticated {
                    TabBarView()
                        .preferredColorScheme(.dark)
                } else {
                    OnboardingView()
                        .preferredColorScheme(.dark)
                }
            }
            .environmentObject(authService)
            .modelContainer(sharedModelContainer)
        }
    }
}
