//
//  File.swift
//  MediaModule
//
//  Created by Kuldeep Tanwar on 27/10/25.
//

import Foundation
public extension String {
    var moduleLocalized: String {
        NSLocalizedString(
            self,
            tableName: "ModuleLocalizable",
            bundle: .localizedModule,
            value: self,
            comment: ""
        )
    }

}

extension Bundle {
    static var localizedModule: Bundle {
        // Get user’s preferred language (e.g. "pt-BR", "zh-Hant", "en")
        guard let preferredLanguage = Locale.preferredLanguages.first else {
            return Bundle.module
        }

        // Try exact match (e.g. "pt-BR.lproj", "zh-Hant.lproj")
        if let path = Bundle.module.path(forResource: preferredLanguage, ofType: "lproj"),
           let bundle = Bundle(path: path) {
            return bundle
        }

        // Try base language (e.g. "pt", "zh")
        let languageCode = Locale(identifier: preferredLanguage).language.languageCode?.identifier ?? "en"
        if let path = Bundle.module.path(forResource: languageCode, ofType: "lproj"),
           let bundle = Bundle(path: path) {
            return bundle
        }

        // Fallback to English
        if let path = Bundle.module.path(forResource: "en", ofType: "lproj"),
           let bundle = Bundle(path: path) {
            return bundle
        }

        // Fallback to module itself if nothing found
        return Bundle.module
    }
}
