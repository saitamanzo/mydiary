//
//  MyDiaryApp.swift
//  MyDiary
//
//  Created by Akira2 on 2025/08/10.
//

import SwiftUI
import FirebaseCore

@main
struct MyDiaryApp: App {
    @StateObject private var authVM = AuthViewModel()
    init() {
        FirebaseApp.configure()
    }
    var body: some Scene {
        WindowGroup {
            AuthGateView()
                .environmentObject(authVM)
        }
    }
}
