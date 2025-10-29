//
//  Transcribe
//
//  Created by Kuldeep Tanwar on 30/09/24.
//

import Foundation
import UIKit

typealias NetworkDataCallback = (Any?, ResponseCode, NSError?) -> Void


enum NetworkRequestType: String {
    case get = "GET"
    case put = "PUT"
    case post = "POST"
    case delete = "DELETE"
    case patch = "PATCH"
}

struct NetworkRequest {
    let url: String!
    let type: NetworkRequestType!
    var params: [String: Any]? = [:]
    var completion: NetworkDataCallback?
    var header: [String: String]?
    var body: Data? = nil
}

struct NetworkingResponse {
    var status: ResponseCode = .empty
    var message: String = ""
    var data: Any?
}

enum ResponseCode: Int {
    case wrongFormat = -1007
    case success = 200
    case created = 201
    case recordExist = 405
    case insufficientFunds = 406
    case failed = 400
    case unauthorised = 401
    case internalServerError = 500
    case serverError = 600
    case noInternet = -1008
    case empty = -1009
}
func isInternetAvailable() -> Bool {
    return Networking.isInternetAvailable()
}
protocol NetworkingDelegate {
    func updatedTaskProgress(_ progress: Double)
}
final class Networking: NSObject {
    
    static let shared: Networking = Networking()
    var session: URLSession!
    var observation: NSKeyValueObservation?
    var delegate: NetworkingDelegate?
    
    override init() {
        super.init()
        session = URLSession(configuration: URLSessionConfiguration.default, delegate: self, delegateQueue: OperationQueue.main)
    }
    
    class func isInternetAvailable() -> Bool {
        let status = try? Reachability().connection
        let isAvailable = status != Reachability.Connection.unavailable
        return isAvailable
    }

    func printRequest(_ request: NetworkRequest) {
        print("Request URL: \(request.url ?? "")")
        print("Request Params: \(request.params ?? [:])")
    }
    func checkForError(_ request: NetworkRequest) -> Bool {
        guard let _ = URL(string: request.url) else {
            request.completion?(nil, .wrongFormat, nil)
            return false
        }
        if !Networking.isInternetAvailable() {
            request.completion?(nil, .noInternet, nil)
//            sceneDelegate?.window?.rootViewController?.showAlert("Internet Unavailable", message: "Please check your internet connection")
            return false
        }
        return true
    }
    func callRequest(_ request: NetworkRequest) {
        guard checkForError(request) else { return }
        var sRequest = URLRequest(url: URL(string: request.url)!)
        sRequest.httpMethod = request.type.rawValue
        if let httpBody = request.params {
            if request.type != .get  {
                if let body = request.body {
                    sRequest.httpBody = body
                } else {
                    do {
                        let b = try JSONSerialization.data(withJSONObject: httpBody, options: .prettyPrinted)
                        sRequest.httpBody = b
                    } catch {
                        print("No Body Found")
                    }
                }
            }
        }
        sRequest.allHTTPHeaderFields = ["Content-Type": "application/json"]
        printRequest(request)
        let task = session.dataTask(with: sRequest) { (data, response, error) in
            guard let completion = request.completion else { return }
            let statusCode = (response as? HTTPURLResponse)?.statusCode ?? 400
             let responseCode = ResponseCode(rawValue: statusCode) ?? .failed
            if let data = data {
                do {
                    let json = try JSONSerialization.jsonObject(with: data, options: .allowFragments)
                    completion(json, responseCode, error as? NSError)
                } catch {
                    print(error)
                    completion(nil, responseCode, error as NSError)
                }
            } else {
                completion(nil, .serverError, error as? NSError)
            }
        }
        task.resume()
        
        observation = task.progress.observe(\.fractionCompleted) { [weak self] progress, _ in
            print("progress: ", progress.fractionCompleted)
            guard let self = self else { return }
            self.delegate?.updatedTaskProgress(progress.fractionCompleted)
        }
    }
    
    func callRequest(_ request: NetworkRequest) async -> NetworkingResponse {
        // Step 1: Check for errors before proceeding
        guard checkForError(request) else {
            return NetworkingResponse(status: .failed, message: "Request validation failed", data: nil)
        }

        // Step 2: Create a URLRequest object
        var sRequest = URLRequest(url: URL(string: request.url)!)
        sRequest.httpMethod = request.type.rawValue

        // Step 3: Set HTTP body if the request type is not GET
        if let httpBody = request.params, request.type != .get {
            if let body = request.body {
                sRequest.httpBody = body
            } else {
                do {
                    let b = try JSONSerialization.data(withJSONObject: httpBody, options: .prettyPrinted)
                    sRequest.httpBody = b
                } catch {
                    return NetworkingResponse(status: .failed, message: "Invalid JSON Body", data: nil)
                }
            }
        }

        // Step 4: Set request headers
        sRequest.allHTTPHeaderFields = ["Content-Type": "application/json"]

        // Step 5: Print request for debugging
        printRequest(request)
        

        do {
            // Step 6: Perform async request
            let (data, response) = try await performTaskWithProgress(sRequest)

            // Step 7: Process the response
            let statusCode = (response as? HTTPURLResponse)?.statusCode ?? 400
            let responseCode = ResponseCode(rawValue: statusCode) ?? .failed

            do {
                let json = try JSONSerialization.jsonObject(with: data, options: .allowFragments)
                return NetworkingResponse(status: responseCode, message: "Success", data: json)
            } catch {
                return NetworkingResponse(status: responseCode, message: "Failed to parse JSON", data: nil)
            }
        } catch {
            // Step 8: Handle errors
            return NetworkingResponse(status: .failed, message: error.localizedDescription, data: nil)
        }
        
        
    }
    
    private func performTaskWithProgress(_ request: URLRequest) async throws -> (Data, URLResponse) {
        return try await withCheckedThrowingContinuation { continuation in
            let task = session.dataTask(with: request) { data, response, error in
                if let error = error {
                    continuation.resume(throwing: error)
                } else if let data = data, let response = response {
                    continuation.resume(returning: (data, response))
                }
            }
            
            // Start observing progress
            observation = task.progress.observe(\.fractionCompleted) { [weak self] progress, _ in
                guard let self = self else { return }
                self.delegate?.updatedTaskProgress(progress.fractionCompleted)
            }
            
            // Start the task
            task.resume()
        }
    }

    
}


extension Networking: URLSessionDataDelegate {
   func urlSession(_ session: URLSession, dataTask: URLSessionDataTask, didReceive response: URLResponse,
                   completionHandler: @escaping (URLSession.ResponseDisposition) -> Void) {   }
   func urlSession(_ session: URLSession, dataTask: URLSessionDataTask, didReceive data: Data) {   }
   func urlSession(_ session: URLSession, task: URLSessionTask, didCompleteWithError error: Error?) {   }
}
struct ErrorData {
    var title: String?
    var message: String?
}

enum NetworkError: Error {
    case failed(error: ErrorData)
}
