//
//  Estimate_AppApp.swift
//  Estimate App
//

import SwiftUI
import SwiftData

@main
struct Estimate_AppApp: App {
    var sharedModelContainer: ModelContainer = {
        let schema = Schema([
            Estimate.self,
            LineItem.self,
            CompanySettings.self,
        ])
        let modelConfiguration = ModelConfiguration(schema: schema, isStoredInMemoryOnly: false)

        do {
            return try ModelContainer(for: schema, configurations: [modelConfiguration])
        } catch {
            fatalError("Could not create ModelContainer: \(error)")
        }
    }()

    var body: some Scene {
        WindowGroup {
            ContentView()
        }
        .modelContainer(sharedModelContainer)
    }
}
