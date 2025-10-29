//
//  AppUrls.swift
//  Transcribe
//
//  Created by Kuldeep Tanwar on 25/09/24.
//

import Foundation
struct AppUrls {
    static let privacyPolicy: String = "https://livintis.notion.site/bgremover-privacy"
    static let termsOfService: String = "https://livintis.notion.site/bgremover-terms"
    
    static let baseUrl: String = "https://lt-ai-dev.onrender.com"
    static let apiKey: String = "483cf22c-d358-41c1-94e3-92b7e998228f"
    
    
    static func removeBackground() -> String {
        return  baseUrl + "/background-remove?api_key=\(apiKey)"
    }
}
