//
//  ContentView.swift
//  MyDiary
//
//  Created by Akira2 on 2025/08/10.
//

import SwiftUI

struct ContentView: View {
    var body: some View {
        TabView {
            HomeView()
                .tabItem {
                    Label("ホーム", systemImage: "house")
                }
            DiaryView()
                .tabItem {
                    Label("日記", systemImage: "book")
                }
            PaymentView()
                .tabItem {
                    Label("支払い", systemImage: "creditcard")
                }
            PhotoView()
                .tabItem {
                    Label("写真", systemImage: "photo")
                }
            SettingsView()
                .tabItem {
                    Label("設定", systemImage: "gear")
                }
        }
    }
}

#Preview {
    ContentView()
}
