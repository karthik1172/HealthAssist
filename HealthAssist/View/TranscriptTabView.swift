//
//  TranscriptTabView.swift
//  HealthAssist
//
//  Created by Karthik Rashinkar on 25/10/25.
//

import SwiftUI

struct TranscriptTabView: View {
    let session: MedicalSession
    
    var body: some View {
        if session.transcript.isEmpty {
            VStack {
                Image(systemName: "pencil.slash")
                    .font(.system(size: 50))
                    .foregroundColor(.gray)
                
                Text("No transcript available.")
                    .font(.subheadline)
                    .foregroundColor(.gray)
            }
        }
        else {
            VStack(alignment: .leading, spacing: 16) {
                Text("Full Transcript")
                    .font(.headline)
                    .foregroundColor(.secondary)
                
                Text(session.transcript)
                    .font(.body)
                    .padding()
                    .background(Color(.systemGray6))
                    .cornerRadius(10)
            }
            .padding()
        }
    }
}

