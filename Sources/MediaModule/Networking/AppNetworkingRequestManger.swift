//
//  Transcribe
//
//  Created by Kuldeep Tanwar on 30/09/24.
//

import Foundation
import UIKit

struct AppNetworkingRequestManger {
    static func processImage(_ image: UIImage) async -> NetworkingResponse {
        
        let maxResolution = 2000.0
        let maxSizeInKB = 300.0
        
        let needResizing = max(image.size.height, image.size.width) > maxResolution
        let finalImage = needResizing ? image.resize(maxResolution) : image
        let compressedImage = ImageCompressor.compressImage(image: finalImage, maxKbSize: maxSizeInKB)
        
        guard let base64ImageString = compressedImage?.base64EncodedString() else {
            return NetworkingResponse(status: .failed, message: "No transcription available", data: nil)
        }
        
        

        let url = AppUrls.removeBackground()

        let params = ["imageBase64": base64ImageString,
                      "format": "png",
                      "dummy": false] as [String : Any]

        var request = NetworkRequest(url: url, type: .post)
        request.params = params

        // Perform the async request
        let response = await Networking.shared.callRequest(request)

        // Check the response and return appropriate NetworkingResponse
        if response.status == .created, let responseData = response.data as? [String: Any] {
            return NetworkingResponse(status: .success, message: "Success", data: responseData)
        } else {
            return response
        }
    }
}

@MainActor
final class BackgroundTaskManager {

    static let shared = BackgroundTaskManager()

    private var backgroundTaskID: UIBackgroundTaskIdentifier = .invalid

    func startBackgroundNetworkRequest(_ image: UIImage) async -> NetworkingResponse {
        // Start a background task safely on the main actor
        let taskID = UIApplication.shared.beginBackgroundTask(withName: "NetworkRequest") { [weak self] in
            Task { @MainActor in
                print("Background task is about to expire")
                self?.endBackgroundTask()
            }
        }

        backgroundTaskID = taskID

        guard taskID != .invalid else {
            print("Failed to start background task")
            return NetworkingResponse(status: .failed, message: "No transcription available", data: nil)
        }

        // Perform the network call outside the main actor to avoid blocking UI
        let response = await AppNetworkingRequestManger.processImage(image)

        endBackgroundTask()
        return response
    }

    func endBackgroundTask() {
        if backgroundTaskID != .invalid {
            UIApplication.shared.endBackgroundTask(backgroundTaskID)
            backgroundTaskID = .invalid
            print("Background task ended")
        }
    }
}
