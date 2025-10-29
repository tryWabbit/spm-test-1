//
//  AppUserDefaults.swift
//  Rephrase
//
//  Created by Kuldeep Tanwar on 30/01/25.
//

import Foundation

struct AppUserDefaults {
    
    @MainActor static var keyConfig = "key_config"
    @MainActor static var keyProUser = "key_isProUser"
    @MainActor static let userIDKey = "key_userID"
    
    static func isAlreadyLaunched() -> Bool {
        let key = "isAlreadyLaunched"
        let result = getBoolForKey(key: key)
        return result
    }
    
    static func setAppAlreadyLaunched() {
        let key = "isAlreadyLaunched"
        setValue(val: true, key: key)
    }
    
    static func isReviewShownOnSave() -> Bool {
        let key = "isReviewShownOnSave"
        let result = getBoolForKey(key: key)
        if !result {
            setValue(val: true, key: key)
        }
        return result
    }
    
    static func isDefaultLanguageSet() -> Bool {
        let key = "isDefaultLanguageSet"
        let result = getBoolForKey(key: key)
        return result
    }
    
    static func setAppDefaultLanguageSet() {
        let key = "isDefaultLanguageSet"
        setValue(val: true, key: key)
    }
    
    // MARK: - Helper methods

    
    // MARK: - Pro user
    @MainActor static func setProUser(pro: Bool) {
        setValue(val: pro, key: keyProUser)
    }
    
    @MainActor static func getProUser() -> Bool {
        return getValue(key: keyProUser) as! Bool
    }
    
    // MARK: - Config
    @MainActor static func setConfig(config: [String: Any]) {
        setValue(val: config, key: keyConfig)
    }
    
    @MainActor static func getConfig() -> [String: Any] {
        return getValue(key: keyConfig) as? [String: Any] ?? [:]
    }
    
    @MainActor static func getUserID() -> String {
        if let userID = self.getValue(key: userIDKey) {
            return userID as? String ?? ""
        } else {
            let id: String = .random(length: 6)
            setValue(val: id, key: userIDKey)
            return id
        }
    }
    
    // MARK: - Utility methods
    private static func setValue(val: Any, key: String) {
        UserDefaults.standard.set(val, forKey: key)
    }
    private static func getValue(key: String) -> Any? {
        return UserDefaults.standard.value(forKey: key)
    }
    private static func getBoolForKey(key: String) -> Bool {
        return UserDefaults.standard.bool(forKey: key)
    }
}
