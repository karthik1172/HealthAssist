//
//  ContentView.swift
//  HealthAssist
//
//  Created by Karthik on 24/10/25.
//

import SwiftUI
import AVFoundation

struct ContentView: View {
    @StateObject private var sessionManager = SessionManager()
    @State private var selectedTab = 0
    
    var body: some View {
        TabView(selection: $selectedTab) {
            RecordingView()
                .environmentObject(sessionManager)
                .tabItem {
                    Label("Record", systemImage: "mic.circle.fill")
                }
                .tag(0)
            
            SessionsListView()
                .environmentObject(sessionManager)
                .tabItem {
                    Label("Sessions", systemImage: "list.bullet.clipboard")
                }
                .tag(1)
        }
    }
}

#Preview {
    ContentView()
}
