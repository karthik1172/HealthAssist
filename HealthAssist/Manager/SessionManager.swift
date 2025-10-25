//
//  SessionManager.swift
//  HealthAssist
//
//  Created by Karthik on 24/10/25.
//

import Foundation
import AVFoundation
import Speech
import CoreML
import Combine

class SessionManager: NSObject, ObservableObject {
    @Published var currentTranscript = ""
    @Published var currentSummary = ""
    @Published var savedSessions: [MedicalSession] = []
    @Published var isProcessing = false
    @Published var currentAudioURL: URL?
    
    private var audioEngine = AVAudioEngine()
    private var speechRecognizer: SFSpeechRecognizer?
    private var recognitionRequest: SFSpeechAudioBufferRecognitionRequest?
    private var recognitionTask: SFSpeechRecognitionTask?
    private var audioRecorder: AVAudioRecorder?
    private let audioSession = AVAudioSession.sharedInstance()
    
    // For local LLM summarization
    private let summaryGenerator = LocalSummaryGenerator()
    
    // For secure storage
    private let secureStorage = SecureStorage()

    override init() {
        super.init()
        setupSpeechRecognition()
        loadSavedSessions()
    }
    
    private func setupSpeechRecognition() {
        speechRecognizer = SFSpeechRecognizer(locale: Locale(identifier: "en-US"))
        
        SFSpeechRecognizer.requestAuthorization { authStatus in
            DispatchQueue.main.async {
                switch authStatus {
                case .authorized:
                    print("Speech recognition authorized")
                case .denied:
                    print("Speech recognition denied")
                case .restricted:
                    print("Speech recognition restricted")
                case .notDetermined:
                    print("Speech recognition not determined")
                @unknown default:
                    print("Speech recognition unknown status")
                }
            }
        }
    }
    
    func startRecording() {
        // Reset current session
        currentTranscript = ""
        currentSummary = ""
        
        // Setup audio session
        do {
            try audioSession.setCategory(.record, mode: .measurement, options: .duckOthers)
            try audioSession.setActive(true, options: .notifyOthersOnDeactivation)
        } catch {
            print("Audio session setup failed: \(error)")
            return
        }
        
        // Start audio recording to file
        startAudioRecording()
        
        // Start speech recognition
        startSpeechRecognition()
    }
    
    private func startAudioRecording() {
        let documentsPath = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0]
        let audioFilename = documentsPath.appendingPathComponent("session_\(Date().timeIntervalSince1970).m4a")
        
        let settings = [
            AVFormatIDKey: Int(kAudioFormatMPEG4AAC),
            AVSampleRateKey: 44100,
            AVNumberOfChannelsKey: 1,
            AVEncoderAudioQualityKey: AVAudioQuality.high.rawValue
        ]
        
        do {
            audioRecorder = try AVAudioRecorder(url: audioFilename, settings: settings)
            audioRecorder?.record()
            currentAudioURL = audioFilename
        } catch {
            print("Audio recording setup failed: \(error)")
        }
    }
    
    private func startSpeechRecognition() {
        recognitionRequest = SFSpeechAudioBufferRecognitionRequest()
        
        let inputNode = audioEngine.inputNode
        
        guard let recognitionRequest = recognitionRequest else {
            print("Unable to create recognition request")
            return
        }
        
        recognitionRequest.shouldReportPartialResults = true
        recognitionRequest.requiresOnDeviceRecognition = true // Use on-device recognition
        
        recognitionTask = speechRecognizer?.recognitionTask(with: recognitionRequest) { [weak self] result, error in
            guard let self = self else { return }
            
            if let result = result {
                DispatchQueue.main.async {
                    self.currentTranscript = result.bestTranscription.formattedString
                }
            }
            
            if error != nil || result?.isFinal == true {
                self.audioEngine.stop()
                inputNode.removeTap(onBus: 0)
                
                self.recognitionRequest = nil
                self.recognitionTask = nil
            }
        }
        
        let recordingFormat = inputNode.outputFormat(forBus: 0)
        inputNode.installTap(onBus: 0, bufferSize: 1024, format: recordingFormat) { buffer, _ in
            self.recognitionRequest?.append(buffer)
        }
        
        audioEngine.prepare()
        
        do {
            try audioEngine.start()
        } catch {
            print("Audio engine couldn't start: \(error)")
        }
    }
    
    func stopRecording() {
        audioEngine.stop()
        recognitionRequest?.endAudio()
        audioRecorder?.stop()
        
        try? audioSession.setActive(false, options: .notifyOthersOnDeactivation)
    }
    
    func generateSummary() async {
        await MainActor.run {
            isProcessing = true
        }
        
        // Use local LLM to generate summary
        let summary = await summaryGenerator.generateSummary(from: currentTranscript)
        print("currentTranscript", currentTranscript)
        
        
        await MainActor.run {
            currentSummary = summary
            isProcessing = false
        }
    }
    
    func saveSession(_ session: MedicalSession) {
        // Encrypt and save locally
        do {
            let encryptedSession = try secureStorage.encrypt(session)
            savedSessions.append(session)
            
            // Save to disk
            try secureStorage.saveToDisk(encryptedSession)
            
        } catch {
            print("Failed to save session: \(error)")
        }
    }
    
    func loadSavedSessions() {
        do {
            savedSessions = try secureStorage.loadAllSessions()
        } catch {
            print("Failed to load sessions: \(error)")
        }
    }
    
    func resetCurrentSession() {
        currentTranscript = ""
        currentSummary = ""
        currentAudioURL = nil
    }
    
    func deleteSession(_ session: MedicalSession) {
        if let index = savedSessions.firstIndex(where: { $0.id == session.id }) {
            savedSessions.remove(at: index)
            try? secureStorage.deleteSession(session.id)
        }
    }
}

// Local LLM for summarization using Core ML
class LocalSummaryGenerator {
    // In a real app, you would load your Core ML model here
    // For demo purposes, we'll use a simple rule-based summarization
    
    func generateSummary(from transcript: String) async -> String {
        // Simulate processing time
        try? await Task.sleep(nanoseconds: 1_000_000_000) // 1 second
        
        // In production, this would use a Core ML model
        // For now, we'll use a simple extraction approach
        let sentences = transcript.components(separatedBy: ". ")
        let keywords = extractKeywords(from: transcript)
        
        // Generate a structured summary
        var summary = "Clinical Note Summary\n"
        summary += "=====================\n\n"
        
        // Extract chief complaint (usually in first few sentences)
        if !sentences.isEmpty {
            summary += "Chief Complaint: \(sentences.first ?? "Not specified")\n\n"
        }
        
        // Look for symptoms
        let symptoms = extractSymptoms(from: transcript)
        if !symptoms.isEmpty {
            summary += "Reported Symptoms:\n"
            symptoms.forEach { summary += "• \($0)\n" }
            summary += "\n"
        }
        
        // Look for medications mentioned
        let medications = extractMedications(from: transcript)
        if !medications.isEmpty {
            summary += "Medications Discussed:\n"
            medications.forEach { summary += "• \($0)\n" }
            summary += "\n"
        }
        
        // Add recommendations
        summary += "Recommendations:\n"
        summary += "• Follow-up as needed\n"
        summary += "• Continue monitoring symptoms\n"
        
        return summary
    }
    
    private func extractKeywords(from text: String) -> [String] {
        // Simple keyword extraction
        let commonWords = Set(["the", "a", "an", "and", "or", "but", "is", "are", "was", "were", "been", "have", "has", "had", "do", "does", "did", "will", "would", "could", "should", "may", "might", "can", "could", "to", "of", "in", "for", "on", "with", "at", "by", "from", "about", "as", "i", "me", "my", "we", "our", "you", "your", "he", "she", "it", "they", "them", "their"])
        
        let words = text.lowercased().components(separatedBy: .whitespacesAndNewlines)
        return words.filter { !commonWords.contains($0) && $0.count > 3 }
    }
    
    private func extractSymptoms(from text: String) -> [String] {
        var symptoms: [String] = []
        let symptomKeywords = ["pain", "ache", "fever", "cough", "fatigue", "nausea", "headache", "dizziness", "shortness of breath", "chest pain", "abdominal pain", "vomiting", "diarrhea", "constipation", "rash", "swelling"]
        
        let lowercasedText = text.lowercased()
        for keyword in symptomKeywords {
            if lowercasedText.contains(keyword) {
                symptoms.append(keyword.capitalized)
            }
        }
        
        return symptoms
    }
    
    private func extractMedications(from text: String) -> [String] {
        var medications: [String] = []
        let medicationKeywords = ["aspirin", "ibuprofen", "acetaminophen", "tylenol", "advil", "antibiotic", "medication", "prescription", "painkiller"]
        
        let lowercasedText = text.lowercased()
        for keyword in medicationKeywords {
            if lowercasedText.contains(keyword) {
                medications.append(keyword.capitalized)
            }
        }
        
        return medications
    }
}
