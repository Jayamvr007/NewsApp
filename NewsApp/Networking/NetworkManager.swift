//
//  NetworkManager.swift
//  NewsApp
//
//  Created by Jayam Verma on 15/02/26.
//

import Foundation
import Combine

protocol NetworkServiceProtocol {
    func fetchArticles(from endpoint: APIEndpoint) -> AnyPublisher<NewsResponse, NetworkError>
}

final class NetworkManager: NetworkServiceProtocol {
    
    static let shared = NetworkManager()
    
    private let session: URLSession
    private let decoder: JSONDecoder
    
    init(session: URLSession = .shared) {
        self.session = session
        self.decoder = JSONDecoder()
    }
    
    func fetchArticles(from endpoint: APIEndpoint) -> AnyPublisher<NewsResponse, NetworkError> {
        guard let url = endpoint.url else {
            return Fail(error: NetworkError.invalidURL)
                .eraseToAnyPublisher()
        }
        
        return session.dataTaskPublisher(for: url)
            .tryMap { output in
                guard let httpResponse = output.response as? HTTPURLResponse else {
                    throw NetworkError.invalidResponse(statusCode: -1)
                }
                
                switch httpResponse.statusCode {
                case 200...299:
                    return output.data
                case 426:
                    throw NetworkError.upgradeRequired
                case 429:
                    throw NetworkError.rateLimited
                default:
                    throw NetworkError.invalidResponse(statusCode: httpResponse.statusCode)
                }
            }
            .decode(type: NewsResponse.self, decoder: decoder)
            .mapError { error in
                if let networkErr = error as? NetworkError {
                    return networkErr
                }
                if error is DecodingError {
                    return .decodingFailed(error)
                }
                let nsError = error as NSError
                if nsError.code == NSURLErrorNotConnectedToInternet
                    || nsError.code == NSURLErrorTimedOut {
                    return .noConnection
                }
                return .requestFailed(error)
            }
            .retry(1)
            .receive(on: DispatchQueue.main)
            .eraseToAnyPublisher()
    }
}
