//
//  PrivacyView.swift
//  HealthAssist
//
//  Created by Karthik Rashinkar on 25/10/25.
//

import SwiftUI

struct PrivacyView: View {
    @Environment(\.dismiss) var dismiss
    
    var body: some View {
        NavigationView {
            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    Text("Privacy & Security")
                        .font(.largeTitle)
                        .fontWeight(.bold)
                    
                    Text("Your privacy is our top priority")
                        .font(.headline)
                        .foregroundColor(.secondary)
                    
                    VStack(alignment: .leading, spacing: 12) {
                        Text("🔐 **End-to-End Encryption**")
                        Text("All patient data is encrypted using AES-256 encryption both at rest and in transit.")
                        
                        Text("📱 **On-Device Processing**")
                        Text("Speech recognition and AI summarization happen entirely on your device. No audio or transcripts are sent to external servers.")
                        
                        Text("🏥 **HIPAA Compliant**")
                        Text("HealthAssist is designed to meet HIPAA requirements for protecting patient health information.")
                        
                        Text("🔑 **Secure Key Management**")
                        Text("Encryption keys are stored securely in the iOS Keychain and never leave your device.")
                        
                        Text("☁️ **Optional Cloud Sync**")
                        Text("Cloud synchronization is optional and uses zero-knowledge encryption. We cannot access your encrypted data.")
                        
                        Text("🗑️ **Data Deletion**")
                        Text("You can permanently delete any session at any time. Deleted data cannot be recovered.")
                    }
                    .padding()
                    .background(Color(.systemGray6))
                    .cornerRadius(10)
                }
                .padding()
            }
            .navigationTitle("Privacy Policy")
            .navigationBarTitleDisplayMode(.inline)
            .navigationBarItems(trailing: Button("Done") {
                dismiss()
            })
        }
    }
}
