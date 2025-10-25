import Foundation
import CryptoKit
import Security

class KeychainManager {
    private let keyIdentifier = "com.healthassist.encryptionkey"
    
    func getOrGenerateKey() throws -> SymmetricKey {
        if let existingKey = try? retrieveKey() {
            return existingKey
        }
        
        let newKey = SymmetricKey(size: .bits256)
        try storeKey(newKey)
        return newKey
    }
    
    private func storeKey(_ key: SymmetricKey) throws {
        let keyData = key.withUnsafeBytes { Data($0) }
        
        let query: [String: Any] = [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrAccount as String: keyIdentifier,
            kSecValueData as String: keyData,
            kSecAttrAccessible as String: kSecAttrAccessibleWhenUnlockedThisDeviceOnly
        ]
        
        // Delete existing key if any (to avoid duplicates)
        SecItemDelete(query as CFDictionary)
        
        let status = SecItemAdd(query as CFDictionary, nil)
        guard status == errSecSuccess else {
            throw StorageError.keychainStoreFailed
        }
    }
    
    private func retrieveKey() throws -> SymmetricKey {
        let query: [String: Any] = [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrAccount as String: keyIdentifier,
            kSecReturnData as String: true,
            kSecMatchLimit as String: kSecMatchLimitOne
        ]
        
        var result: AnyObject?
        let status = SecItemCopyMatching(query as CFDictionary, &result)
        
        guard status == errSecSuccess,
              let keyData = result as? Data else {
            throw StorageError.keychainRetrieveFailed
        }
        
        return SymmetricKey(data: keyData)
    }
}
