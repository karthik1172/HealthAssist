//
//  SummaryTabView.swift
//  HealthAssist
//
//  Created by Karthik Rashinkar on 25/10/25.
//

import SwiftUI

struct SummaryTabView: View {
    let session: MedicalSession
    @StateObject private var audioPlayer = AudioPlayerManager()
    
    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            // Session info
            VStack(alignment: .leading, spacing: 8) {
                Label(session.formattedDate, systemImage: "calendar")
                    .font(.subheadline)
                    .foregroundColor(.secondary)
                
                if let audioURL = session.audioURL {
                    HStack(spacing: 16) {
                        Label("Audio recording available", systemImage: "waveform")
                            .font(.subheadline)
                            .foregroundColor(.blue)
                            // Apply bounce only when playing
                            .symbolEffect(
                                .bounce.up.byLayer,
                                value: audioPlayer.isPlaying
                            )

                        Spacer()
                        
                        Button(action: {
                            if audioPlayer.isPlaying {
                                audioPlayer.pauseAudio()
                            } else {
                                audioPlayer.playAudio(from: audioURL)
                            }
                        }) {
                            Image(systemName: audioPlayer.isPlaying ? "pause.circle.fill" : "play.circle.fill")
                                .font(.system(size: 36))
                                .foregroundColor(.blue)
                                .symbolEffect(
                                    .bounce.up,
                                    value: audioPlayer.isPlaying
                                )
                        }
                        .buttonStyle(.plain)
                    }
                }
            }
            .padding()
            .background(Color(.systemGray6))
            .cornerRadius(10)
            
            // Summary
            VStack(alignment: .leading, spacing: 8) {
                Text("Clinical Summary")
                    .font(.headline)
                    .foregroundColor(.secondary)
                
                Text(session.summary)
                    .font(.body)
                    .padding()
                    .background(Color(.systemBackground))
                    .cornerRadius(10)
            }
        }
        .padding()
    }
}
