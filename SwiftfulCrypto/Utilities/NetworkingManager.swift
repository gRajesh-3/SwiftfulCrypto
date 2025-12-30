//
//  NetworkingManager.swift
//  SwiftfulCrypto
//
//  Created by Rajesh Gunasekar on 17/09/25.
//

import Foundation
import Combine

class NetworkingManager {
    
    enum NetworkingError: LocalizedError {
        case badServerResponse(URL)
        case unknown
        
        var errorDescription: String? {
            switch self {
            case .badServerResponse(let url): return "[🔥] Bad response from server: \(url)"
            case .unknown: return "[⚠️] Unknown error occured."
            }
        }
    }
    
    static func downloadData(url: URL) -> AnyPublisher<Data, Error> {
        return URLSession.shared.dataTaskPublisher(for: url)
//            .subscribe(on: DispatchQueue.global(qos: .default)) // by default, combine runs task in background thread
            .tryMap({ try handleOutput(output: $0, url: url) })
            .eraseToAnyPublisher()
    }
    
    private static func handleOutput(output: URLSession.DataTaskPublisher.Output, url: URL) throws -> Data {
        guard
            let response = output.response as? HTTPURLResponse,
            response.statusCode >= 200 && response.statusCode < 300 else {
            throw NetworkingError.badServerResponse(url)
        }
        return output.data
    }
    
    static func handleCompletion(completion: Subscribers.Completion<Error>) {
        switch completion {
        case .finished:
            break
        case .failure(let error):
            print(error.localizedDescription)
        }
    }
}
