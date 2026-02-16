//
//  NetworkError.swift
//  NewsApp
//
//  Created by Jayam Verma on 15/02/26.
//

import Foundation

enum NetworkError: LocalizedError {
    case invalidURL
    case requestFailed(Error)
    case invalidResponse(statusCode: Int)
    case decodingFailed(Error)
    case rateLimited
    case upgradeRequired
    case noConnection
    case unknown
    
    var errorDescription: String? {
        switch self {
        case .invalidURL:
            return "Something went wrong with the request."
        case .requestFailed(let error):
            return "Request failed: \(error.localizedDescription)"
        case .invalidResponse(let code):
            return "Server returned an error (HTTP \(code))."
        case .decodingFailed:
            return "Couldn't parse the server response."
        case .rateLimited:
            return "Too many requests. Please wait a moment and try again."
        case .upgradeRequired:
            return "NewsAPI free plan limit reached. Only page 1 is available on the free tier."
        case .noConnection:
            return "No internet connection. Please check your network settings."
        case .unknown:
            return "An unexpected error occurred."
        }
    }
}
