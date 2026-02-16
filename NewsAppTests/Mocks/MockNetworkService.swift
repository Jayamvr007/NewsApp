//
//  MockNetworkService.swift
//  NewsAppTests
//
//  Created by Jayam Verma on 15/02/26.
//

import Foundation
import Combine
@testable import NewsApp

final class MockNetworkService: NetworkServiceProtocol {
    
    var mockResponse: NewsResponse?
    var mockError: NetworkError?
    var fetchCallCount = 0
    var lastEndpoint: APIEndpoint?
    
    func fetchArticles(from endpoint: APIEndpoint) -> AnyPublisher<NewsResponse, NetworkError> {
        fetchCallCount += 1
        lastEndpoint = endpoint
        
        if let error = mockError {
            return Fail(error: error)
                .receive(on: DispatchQueue.main)
                .eraseToAnyPublisher()
        }
        
        guard let response = mockResponse else {
            return Fail(error: .unknown)
                .receive(on: DispatchQueue.main)
                .eraseToAnyPublisher()
        }
        
        return Just(response)
            .setFailureType(to: NetworkError.self)
            .receive(on: DispatchQueue.main)
            .eraseToAnyPublisher()
    }
}

// MARK: - Test Helpers

extension Article {
    static func stub(
        title: String = "Test Article",
        source: String = "Test Source",
        url: String = "https://example.com/article",
        description: String? = "Test description",
        imageURL: String? = nil,
        publishedAt: String = "2026-02-14T12:00:00Z"
    ) -> Article {
        Article(
            source: Source(id: nil, name: source),
            author: "Test Author",
            title: title,
            description: description,
            url: url,
            urlToImage: imageURL,
            publishedAt: publishedAt,
            content: "Full test content here."
        )
    }
}

extension NewsResponse {
    static func stub(articles: [Article], totalResults: Int? = nil) -> NewsResponse {
        NewsResponse(
            status: "ok",
            totalResults: totalResults ?? articles.count,
            articles: articles
        )
    }
}
