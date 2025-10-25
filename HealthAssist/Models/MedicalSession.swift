//
//  MedicalSession.swift
//  HealthAssist
//
//  Created by Karthik on 24/10/25.
//

import Foundation
import CryptoKit
import Security
import Combine

// MARK: - Data Models

struct MedicalSession: Identifiable, Codable {
    let id: UUID
    let date: Date
    let patientName: String
    let transcript: String
    let summary: String
    let audioURL: URL?
    let isEncrypted: Bool = true
    
    var formattedDate: String {
        let formatter = DateFormatter()
        formatter.dateStyle = .medium
        formatter.timeStyle = .short
        return formatter.string(from: date)
    }
}

// Make HealthData Codable
//extension HealthData: Codable {}

struct EncryptedSession: Codable {
    let id: UUID
    let encryptedData: Data
    let nonce: Data
    let tag: Data
    let date: Date
}

// MARK: - Storage Errors

enum StorageError: LocalizedError {
    case encryptionFailed
    case decryptionFailed
    case keychainStoreFailed
    case keychainRetrieveFailed
    case fileWriteFailed
    case fileReadFailed
    
    var errorDescription: String? {
        switch self {
        case .encryptionFailed:
            return "Failed to encrypt session data"
        case .decryptionFailed:
            return "Failed to decrypt session data"
        case .keychainStoreFailed:
            return "Failed to store encryption key in keychain"
        case .keychainRetrieveFailed:
            return "Failed to retrieve encryption key from keychain"
        case .fileWriteFailed:
            return "Failed to write encrypted data to disk"
        case .fileReadFailed:
            return "Failed to read encrypted data from disk"
        }
    }
}
