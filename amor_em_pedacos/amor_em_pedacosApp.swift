//
//  amor_em_pedacosApp.swift
//  amor_em_pedacos
//
//  Created by fabio on 5/29/25.
//

import SwiftUI

@main
struct amor_em_pedacosApp: App {
    let persistenceController = PersistenceController.shared

    var body: some Scene {
        WindowGroup {
            ContentView()
                .environment(\.managedObjectContext, persistenceController.container.viewContext)
        }
    }
}
