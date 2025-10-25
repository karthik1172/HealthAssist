//
//  SessionsListView.swift
//  HealthAssist
//
//  Created by Karthik on 24/10/25.
//

import SwiftUI

struct SessionsListView: View {
    @EnvironmentObject var sessionManager: SessionManager
    @State private var searchText = ""
    @State private var selectedSession: MedicalSession?
    @State private var sessionToExport: MedicalSession?
    
    var filteredSessions: [MedicalSession] {
        if searchText.isEmpty {
            return sessionManager.savedSessions
        } else {
            return sessionManager.savedSessions.filter { session in
                session.patientName.localizedCaseInsensitiveContains(searchText) ||
                session.summary.localizedCaseInsensitiveContains(searchText) ||
                session.transcript.localizedCaseInsensitiveContains(searchText)
            }
        }
    }
    
    var body: some View {
        NavigationView {
            VStack {
                if sessionManager.savedSessions.isEmpty {
                    EmptySessionsView()
                } else {
                    List {
                        ForEach(filteredSessions) { session in
                            SessionRowView(session: session)
                                .onTapGesture {
                                    selectedSession = session
                                }
                                .swipeActions(edge: .trailing, allowsFullSwipe: false) {
                                    Button(role: .destructive) {
                                        deleteSession(session)
                                    } label: {
                                        Label("Delete", systemImage: "trash")
                                    }
                                }
                        }
                    }
                    .searchable(text: $searchText, prompt: "Search sessions...")
                }
            }
            .navigationTitle("Medical Sessions")
            .navigationBarTitleDisplayMode(.large)
            .sheet(item: $selectedSession) { session in
                SessionDetailView(session: session)
            }
        }
    }
    
    private func deleteSession(_ session: MedicalSession) {
        withAnimation {
            sessionManager.deleteSession(session)
        }
    }
}
