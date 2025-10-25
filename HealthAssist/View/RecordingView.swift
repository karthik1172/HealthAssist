//
//  RecordingView.swift
//  HealthAssist
//
//  Created by Karthik Rashinkar on 25/10/25.
//

import SwiftUI

struct RecordingView: View {
    @EnvironmentObject var sessionManager: SessionManager
    @State private var isRecording = false
    @State private var showingSummary = false
    @State private var editedSummary = ""
    @State private var patientName = ""
    
    var body: some View {
        NavigationView {
            VStack(spacing: 20) {
                // Patient Info Section
                VStack(alignment: .leading, spacing: 10) {
                    Text("Patient Information")
                        .font(.headline)
                        .foregroundColor(.secondary)
                    
                    TextField("Patient Name (Optional)", text: $patientName)
                        .textFieldStyle(RoundedBorderTextFieldStyle())
                    
                }
                .padding()
                .background(Color(.systemGray6))
                .cornerRadius(12)
                
                // Real-time Transcription Display
                VStack(alignment: .leading, spacing: 8) {
                    HStack {
                        Text("Live Transcription")
                            .font(.headline)
                            .foregroundColor(.secondary)
                        
                        Spacer()
                        
                        if isRecording {
                            HStack(spacing: 4) {
                                Circle()
                                    .fill(Color.red)
                                    .frame(width: 8, height: 8)
                                    .animation(.easeInOut(duration: 0.8).repeatForever(), value: isRecording)
                                Text("Recording")
                                    .font(.caption)
                                    .foregroundColor(.red)
                            }
                        }
                    }
                    
                    ScrollViewReader { proxy in
                        ScrollView {
                            Text(sessionManager.currentTranscript.isEmpty ? "Transcription will appear here..." : sessionManager.currentTranscript)
                                .font(.system(.body, design: .rounded))
                                .foregroundColor(sessionManager.currentTranscript.isEmpty ? .gray : .primary)
                                .frame(maxWidth: .infinity, alignment: .leading)
                                .padding()
                                .id("bottom")
                        }
                        .frame(maxHeight: 300)
                        .background(Color(.systemBackground))
                        .cornerRadius(12)
                        .overlay(
                            RoundedRectangle(cornerRadius: 12)
                                .stroke(Color.gray.opacity(0.3), lineWidth: 1)
                        )
                        .onChange(of: sessionManager.currentTranscript) { _ in
                            withAnimation {
                                proxy.scrollTo("bottom", anchor: .bottom)
                            }
                        }
                    }
                }
                .padding(.horizontal)
                
                // Recording Button
                Button(action: toggleRecording) {
                    ZStack {
                        Circle()
                            .fill(isRecording ? Color.red : Color.blue)
                            .frame(width: 120, height: 120)
                        
                        Image(systemName: isRecording ? "stop.fill" : "mic.fill")
                            .font(.system(size: 50))
                            .foregroundColor(.white)
                    }
                }
                .scaleEffect(isRecording ? 1.1 : 1.0)
                .animation(.easeInOut(duration: 0.3), value: isRecording)
                
                // Status Text
                Text(isRecording ? "Tap to stop recording" : "Tap to start recording")
                    .font(.subheadline)
                    .foregroundColor(.secondary)
                
                Spacer()
            }
            .padding(.top)
            .navigationTitle("HealthAssist")
            .navigationBarTitleDisplayMode(.large)
            .sheet(isPresented: $showingSummary) {
                SummaryEditView(
                    summary: $editedSummary,
                    patientName: patientName,
                    onSave: saveSummary
                )
            }
        }
    }
    
    private func toggleRecording() {
        if isRecording {
            stopRecording()
        } else {
            startRecording()
        }
    }
    
    private func startRecording() {
        sessionManager.startRecording()
        isRecording = true
    }
    
    private func stopRecording() {
        sessionManager.stopRecording()
        isRecording = false
        
        // Generate summary
        Task {
            await sessionManager.generateSummary()
            editedSummary = sessionManager.currentSummary
            showingSummary = true
        }
    }
    
    private func saveSummary() {
        let session = MedicalSession(
            id: UUID(),
            date: Date(),
            patientName: patientName.isEmpty ? "Anonymous" : patientName,
            transcript: sessionManager.currentTranscript,
            summary: editedSummary,
            audioURL: sessionManager.currentAudioURL
        )
        
        sessionManager.saveSession(session)
        
        // Reset for next session
        patientName = ""
        sessionManager.resetCurrentSession()
        showingSummary = false
    }
}

