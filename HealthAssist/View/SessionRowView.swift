//
//  SessionRowView.swift
//  HealthAssist
//
//  Created by Karthik Rashinkar on 25/10/25.
//

import SwiftUI

struct SessionRowView: View {
    let session: MedicalSession
    
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Image(systemName: "person.fill")
                    .foregroundColor(.blue)
                Text(session.patientName)
                    .font(.headline)
                Spacer()
                Text(session.formattedDate)
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
            
            // Summary preview
            Text(session.summary)
                .font(.subheadline)
                .foregroundColor(.secondary)
                .lineLimit(2)
            
            // Encryption indicator
            HStack {
                Image(systemName: "lock.fill")
                    .font(.caption2)
                    .foregroundColor(.green)
                Text("Encrypted")
                    .font(.caption2)
                    .foregroundColor(.green)
            }
        }
        .padding(.vertical, 4)
    }
}

