# 🩺 HealthAssist
Your AI-Powered Medical Notes Assistant

HealthAssist is a privacy-first iOS application that helps doctors, clinicians, and patients securely
record, transcribe, and summarize medical conversations — entirely on-device
using Apple’s Core ML and Speech framework.

## 🚀 Features

### 🎙️ Real-Time Voice Transcription
Convert doctor-patient conversations to text instantly using Apple’s Speech framework.

### 🧠 AI-Powered Summarization (On-Device)
Automatically generate concise summaries of medical sessions using a Core ML model, ensuring all processing happens locally.

### 🔐 End-to-End Data Security
Sessions are AES-256 encrypted and stored securely using Keychain, Secure Enclave, and File Protection APIs.

### 💾 Persistent Session Storage
Saved transcripts and summaries are securely stored and reloaded from the app’s sandboxed directory.

### 📱 Elegant SwiftUI Interface
Clean and modern UI built with SwiftUI, featuring:

List of previous sessions

Detailed transcript + summary view

Audio playback using AVFoundation

## 🧩 Architecture Overview

### Tech Stack:

Language: Swift

Frameworks: SwiftUI, Combine, Speech, AVFoundation, CryptoKit, CoreML

Pattern: MVVM

### Architecture Flow:
Audio Input
     ↓  
Speech Framework → Transcription  
     ↓  
Core ML Model → Summarization  
     ↓  
AES Encryption → Secure Storage  
     ↓  
SwiftUI View → Display Transcript + Summary

## 🔒 Security Design

Uses AES-256 encryption for all session files.

Keys are stored in the Keychain, protected by Secure Enclave.

Data is accessible only when the device is unlocked (kSecAttrAccessibleWhenUnlockedThisDeviceOnly).

Complies with HIPAA-grade privacy principles — no cloud uploads or server storage.

## 🧠 Core ML Model

The summarization engine is based on a locally hosted transformer model, fine-tuned for short medical text summaries.
Optionally, you can integrate OpenAI Whisper for enhanced transcription quality (runs on-device via Core ML conversion).
