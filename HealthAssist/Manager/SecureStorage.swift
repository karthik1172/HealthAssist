//
//  SecureStorage.swift
//  HealthAssist
//
//  Created by Karthik on 25/10/25.
//

import Foundation
import CryptoKit
import Security
import Combine

class SecureStorage {
    private let keychain = KeychainManager()
    private let fileManager = FileManager.default
    private let documentsDirectory: URL
    
    init() {
        documentsDirectory = fileManager.urls(for: .documentDirectory, in: .userDomainMask)[0]
        createSecureDirectory()
    }
    
    private func createSecureDirectory() {
        let secureDir = documentsDirectory.appendingPathComponent("SecureSessions")
        if !fileManager.fileExists(atPath: secureDir.path) {
            try? fileManager.createDirectory(at: secureDir, withIntermediateDirectories: true)
            
            // Set file protection
            try? fileManager.setAttributes(
                [.protectionKey: FileProtectionType.completeUnlessOpen],
                ofItemAtPath: secureDir.path
            )
        }
    }
    
    func encrypt(_ session: MedicalSession) throws -> EncryptedSession {
        // Get or generate encryption key
        let key = try keychain.getOrGenerateKey()
        
        // Serialize session to JSON
        let encoder = JSONEncoder()
        let sessionData = try encoder.encode(session)
        
        // Encrypt using AES-GCM
        let sealedBox = try AES.GCM.seal(sessionData, using: key)
        
        guard let encryptedData = sealedBox.combined else {
            throw StorageError.encryptionFailed
        }
        
        return EncryptedSession(
            id: session.id,
            encryptedData: encryptedData,
            nonce: sealedBox.nonce.withUnsafeBytes { Data($0) },
            tag: sealedBox.tag,
            date: session.date
        )
    }
    
    func decrypt(_ encryptedSession: EncryptedSession) throws -> MedicalSession {
        let key = try keychain.getOrGenerateKey()
        
        // Create sealed box from encrypted data
        let sealedBox = try AES.GCM.SealedBox(
            nonce: AES.GCM.Nonce(data: encryptedSession.nonce),
            ciphertext: encryptedSession.encryptedData,
            tag: encryptedSession.tag
        )
        
        // Decrypt
        let decryptedData = try AES.GCM.open(sealedBox, using: key)
        
        // Deserialize
        let decoder = JSONDecoder()
        return try decoder.decode(MedicalSession.self, from: decryptedData)
    }
    
    func saveToDisk(_ encryptedSession: EncryptedSession) throws {
        let secureDir = documentsDirectory.appendingPathComponent("SecureSessions")
        let fileURL = secureDir.appendingPathComponent("\(encryptedSession.id.uuidString).encrypted")
        
        let encoder = JSONEncoder()
        let data = try encoder.encode(encryptedSession)
        
        try data.write(to: fileURL, options: [.atomic, .completeFileProtectionUnlessOpen])
    }
    
    func loadAllSessions() throws -> [MedicalSession] {
        let secureDir = documentsDirectory.appendingPathComponent("SecureSessions")
        
        guard fileManager.fileExists(atPath: secureDir.path) else {
            return []
        }
        
        let files = try fileManager.contentsOfDirectory(at: secureDir, includingPropertiesForKeys: nil)
        let encryptedFiles = files.filter { $0.pathExtension == "encrypted" }
        
        var sessions: [MedicalSession] = []
        
        for fileURL in encryptedFiles {
            do {
                let data = try Data(contentsOf: fileURL)
                let decoder = JSONDecoder()
                let encryptedSession = try decoder.decode(EncryptedSession.self, from: data)
                let session = try decrypt(encryptedSession)
                sessions.append(session)
            } catch {
                print("Failed to load session from \(fileURL): \(error)")
            }
        }
        
        return sessions.sorted { $0.date > $1.date }
    }
    
    func deleteSession(_ id: UUID) throws {
        let secureDir = documentsDirectory.appendingPathComponent("SecureSessions")
        let fileURL = secureDir.appendingPathComponent("\(id.uuidString).encrypted")
        
        if fileManager.fileExists(atPath: fileURL.path) {
            try fileManager.removeItem(at: fileURL)
        }
    }
}
