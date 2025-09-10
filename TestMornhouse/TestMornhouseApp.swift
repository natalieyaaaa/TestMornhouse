//
//  TestMornhouseApp.swift
//  TestMornhouse
//
//  Created by natautsu on 10.09.2025.
//

import SwiftUI
import CoreData

@main
struct TestMornhouseApp: App {
    
    let persistenceController = PersistenceController.shared

    var body: some Scene {
        WindowGroup {
            MainView()
                .environment(\.managedObjectContext, persistenceController.container.viewContext)
                .preferredColorScheme(.light)

        }
    }
}
