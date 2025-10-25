//
//  AboutView.swift
//  HealthAssist
//
//  Created by Karthik Rashinkar on 25/10/25.
//

import SwiftUI

struct AboutView: View {
    @Environment(\.dismiss) var dismiss
    
    var body: some View {
        NavigationView {
            ScrollView {
                VStack(spacing: 20) {
                    Image(systemName: "cross.case.fill")
                        .font(.system(size: 80))
                        .foregroundColor(.blue)
                    
                    Text("HealthAssist")
                        .font(.largeTitle)
                        .fontWeight(.bold)
                    
                    Text("Version 1.0.0")
                        .foregroundColor(.secondary)
                    
                    Text("AI-Powered Medical Note Assistant")
                        .font(.headline)
                    
                    VStack(alignment: .leading, spacing: 12) {
                        FeatureRow(icon: "mic.fill", text: "Real-time voice transcription")
                        FeatureRow(icon: "brain", text: "On-device AI summarization")
                        FeatureRow(icon: "lock.shield.fill", text: "End-to-end encryption")
                        FeatureRow(icon: "heart.text.square.fill", text: "HealthKit integration")
                        FeatureRow(icon: "icloud.fill", text: "Secure cloud sync")
                    }
                    .padding()
                    .background(Color(.systemGray6))
                    .cornerRadius(10)
                    
                    Text("© 2025 HealthAssist Inc.\nAll rights reserved.")
                        .font(.caption)
                        .foregroundColor(.secondary)
                        .multilineTextAlignment(.center)
                        .padding(.top, 20)
                }
                .padding()
            }
            .navigationTitle("About")
            .navigationBarTitleDisplayMode(.inline)
            .navigationBarItems(trailing: Button("Done") {
                dismiss()
            })
        }
    }
}
