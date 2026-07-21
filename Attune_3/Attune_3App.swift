//
//  Attune_3App.swift
//  Attune_3
//
//  Created by Onkar Dureja on 19/02/26.
//

import SwiftUI
import SwiftData

@main
struct Attune_3App: App {
    var body: some Scene {
        WindowGroup {
            ContentView()
                .preferredColorScheme(.dark)
        }
        .modelContainer(for: PracticeSession.self)
    }
}
