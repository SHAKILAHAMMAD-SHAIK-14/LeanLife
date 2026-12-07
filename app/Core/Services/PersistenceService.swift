//
//  PersistenceService.swift
//  LeanLife
//

import CryptoKit
import Foundation
import Security

struct UserWellnessSnapshot: Codable, Sendable {
    var profile: UserProfile
    var foodEntries: [FoodEntry]
    var waterLogs: [WaterLogEntry]
    var workoutLogs: [WorkoutLog]
    var weightEntries: [WeightEntry]
    var coachMessages: [CoachMessage]
}

struct StoredLocalAccount: Codable, Sendable {
    let uid: String
    let email: String
    let fullName: String
    let saltHex: String
    let passwordHashHex: String
    let provider: String
}

enum PersistenceError: LocalizedError {
    case encodingFailed
    case decodingFailed
    case keychainFailure(OSStatus)

    var errorDescription: String? {
        switch self {
        case .encodingFailed: return "Could not encode wellness data for storage."
        case .decodingFailed: return "Saved wellness data appears corrupted."
        case .keychainFailure(let status): return "Secure storage error (code \(status))."
        }
    }
}

/// Handles atomic JSON persistence for user wellness data and Keychain-backed local auth fallback.
@MainActor
final class PersistenceService {
    static let shared = PersistenceService()

    private let fileManager = FileManager.default
    private let encoder: JSONEncoder = {
        let encoder = JSONEncoder()
        encoder.dateEncodingStrategy = .iso8601
        encoder.outputFormatting = [.prettyPrinted, .sortedKeys]
        return encoder
    }()

    private let decoder: JSONDecoder = {
        let decoder = JSONDecoder()
        decoder.dateDecodingStrategy = .iso8601
        return decoder
    }()

    private let sessionKey = "com.leanlife.activeSessionUID"
    private let accountsKey = "com.leanlife.localAccounts"

    private init() {}

    private var appSupportDirectory: URL {
        let base = fileManager.urls(for: .applicationSupportDirectory, in: .userDomainMask).first
            ?? fileManager.temporaryDirectory
        let dir = base.appendingPathComponent("LeanLife", isDirectory: true)
        if !fileManager.fileExists(atPath: dir.path) {
            try? fileManager.createDirectory(at: dir, withIntermediateDirectories: true)
        }
        return dir
    }

    private func snapshotURL(for uid: String) -> URL {
        let safeUID = uid.replacingOccurrences(of: "/", with: "_")
        return appSupportDirectory.appendingPathComponent("wellness_\(safeUID).json")
    }

    func loadSnapshot(for uid: String) throws -> UserWellnessSnapshot? {
        let url = snapshotURL(for: uid)
        guard fileManager.fileExists(atPath: url.path) else { return nil }
        let data = try Data(contentsOf: url)
        do {
            return try decoder.decode(UserWellnessSnapshot.self, from: data)
        } catch {
            throw PersistenceError.decodingFailed
        }
    }

    func saveSnapshot(_ snapshot: UserWellnessSnapshot) throws {
        let url = snapshotURL(for: snapshot.profile.id)
        let data: Data
        do {
            data = try encoder.encode(snapshot)
        } catch {
            throw PersistenceError.encodingFailed
        }
        try data.write(to: url, options: [.atomic, .completeFileProtection])
    }

    func deleteSnapshot(for uid: String) {
        let url = snapshotURL(for: uid)
        try? fileManager.removeItem(at: url)
    }

    // MARK: - Keychain Helpers (Session & Local Auth Fallback)

    func saveActiveSessionUID(_ uid: String?) {
        if let uid {
            saveKeychainString(uid, account: sessionKey)
        } else {
            deleteKeychainItem(account: sessionKey)
        }
    }

    func loadActiveSessionUID() -> String? {
        readKeychainString(account: sessionKey)
    }

    func loadLocalAccounts() -> [StoredLocalAccount] {
        guard let raw = readKeychainString(account: accountsKey),
              let data = raw.data(using: .utf8),
              let accounts = try? decoder.decode([StoredLocalAccount].self, from: data) else {
            return []
        }
        return accounts
    }

    func saveLocalAccounts(_ accounts: [StoredLocalAccount]) throws {
        guard let data = try? encoder.encode(accounts),
              let raw = String(data: data, encoding: .utf8) else {
            throw PersistenceError.encodingFailed
        }
        saveKeychainString(raw, account: accountsKey)
    }

    static func generateSaltHex() -> String {
        var bytes = [UInt8](repeating: 0, count: 16)
        _ = SecRandomCopyBytes(kSecRandomDefault, bytes.count, &bytes)
        return bytes.map { String(format: "%02x", $0) }.joined()
    }

    static func hashPassword(_ password: String, saltHex: String) -> String {
        let input = Data((saltHex + ":" + password).utf8)
        let digest = SHA256.hash(data: input)
        return digest.map { String(format: "%02x", $0) }.joined()
    }

    private func saveKeychainString(_ value: String, account: String) {
        guard let data = value.data(using: .utf8) else { return }
        let query: [String: Any] = [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrService as String: "com.leanlife.app",
            kSecAttrAccount as String: account
        ]
        SecItemDelete(query as CFDictionary)
        var attributes = query
        attributes[kSecValueData as String] = data
        attributes[kSecAttrAccessible as String] = kSecAttrAccessibleAfterFirstUnlockThisDeviceOnly
        SecItemAdd(attributes as CFDictionary, nil)
    }

    private func readKeychainString(account: String) -> String? {
        let query: [String: Any] = [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrService as String: "com.leanlife.app",
            kSecAttrAccount as String: account,
            kSecReturnData as String: true,
            kSecMatchLimit as String: kSecMatchLimitOne
        ]
        var result: AnyObject?
        let status = SecItemCopyMatching(query as CFDictionary, &result)
        guard status == errSecSuccess,
              let data = result as? Data,
              let string = String(data: data, encoding: .utf8) else {
            return nil
        }
        return string
    }

    private func deleteKeychainItem(account: String) {
        let query: [String: Any] = [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrService as String: "com.leanlife.app",
            kSecAttrAccount as String: account
        ]
        SecItemDelete(query as CFDictionary)
    }
}
