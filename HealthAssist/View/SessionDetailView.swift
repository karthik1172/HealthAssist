//
//  SessionDetailView.swift
//  HealthAssist
//
//  Created by Karthik Rashinkar on 25/10/25.
//

import SwiftUI

struct SessionDetailView: View {
    let session: MedicalSession
    @Environment(\.dismiss) var dismiss
    @State private var selectedTab = 0
    
    var body: some View {
        NavigationView {
            VStack {
                // Tab selector
                Picker("View", selection: $selectedTab) {
                    Text("Summary").tag(0)
                    Text("Transcript").tag(1)
                }
                .pickerStyle(SegmentedPickerStyle())
                .padding()
                
                ScrollView {
                    switch selectedTab {
                    case 0:
                        SummaryTabView(session: session)
                    case 1:
                        TranscriptTabView(session: session)
                    default:
                        EmptyView()
                    }
                }
            }
            .navigationTitle(session.patientName)
            .navigationBarTitleDisplayMode(.large)
            .navigationBarItems(trailing: Button("Done") {
                dismiss()
            })
        }
    }
}

