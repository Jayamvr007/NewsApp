//
//  NetworkManagerTests.swift
//  NewsAppTests
//
//  Created by Jayam Verma on 15/02/26.
//

import XCTest
import Combine
@testable import NewsApp

final class NetworkManagerTests: XCTestCase {
    
    private var cancellables: Set<AnyCancellable>!
    
    override func setUp() {
        super.setUp()
        cancellables = []
    }
    
    override func tearDown() {
        cancellables = nil
        super.tearDown()
    }
    
    func testEndpointURL_topHeadlines_isConstructedCorrectly() {
        let endpoint = APIEndpoint.topHeadlines(category: "technology", page: 1)
        let url = endpoint.url
        
        XCTAssertNotNil(url)
        XCTAssertTrue(url!.absoluteString.contains("top-headlines"))
        XCTAssertTrue(url!.absoluteString.contains("category=technology"))
        XCTAssertTrue(url!.absoluteString.contains("page=1"))
        XCTAssertTrue(url!.absoluteString.contains("country=us"))
    }
    
    func testEndpointURL_search_isConstructedCorrectly() {
        let endpoint = APIEndpoint.searchArticles(query: "swift", page: 2)
        let url = endpoint.url
        
        XCTAssertNotNil(url)
        XCTAssertTrue(url!.absoluteString.contains("everything"))
        XCTAssertTrue(url!.absoluteString.contains("q=swift"))
        XCTAssertTrue(url!.absoluteString.contains("page=2"))
        XCTAssertTrue(url!.absoluteString.contains("language=en"))
    }
    
    func testMockService_returnsExpectedArticles() {
        // Given
        let mockService = MockNetworkService()
        let articles = [
            Article.stub(title: "Test 1", url: "https://example.com/1"),
            Article.stub(title: "Test 2", url: "https://example.com/2")
        ]
        mockService.mockResponse = .stub(articles: articles)
        
        let expectation = expectation(description: "fetched articles")
        
        // When
        mockService.fetchArticles(from: .topHeadlines(category: "general", page: 1))
            .sink(receiveCompletion: { completion in
                if case .failure = completion {
                    XCTFail("Should not fail")
                }
            }, receiveValue: { response in
                // Then
                XCTAssertEqual(response.status, "ok")
                XCTAssertEqual(response.articles.count, 2)
                XCTAssertEqual(response.articles[0].title, "Test 1")
                expectation.fulfill()
            })
            .store(in: &cancellables)
        
        wait(for: [expectation], timeout: 5)
    }
    
    func testMockService_returnsError() {
        // Given
        let mockService = MockNetworkService()
        mockService.mockError = .rateLimited
        
        let expectation = expectation(description: "error received")
        
        // When
        mockService.fetchArticles(from: .topHeadlines(category: "general", page: 1))
            .sink(receiveCompletion: { completion in
                if case .failure(let error) = completion {
                    // Then
                    XCTAssertEqual(error, .rateLimited)
                    expectation.fulfill()
                }
            }, receiveValue: { _ in
                XCTFail("Should not receive value")
            })
            .store(in: &cancellables)
        
        wait(for: [expectation], timeout: 5)
    }
}

// MARK: - NetworkError needs Equatable for test assertions

extension NetworkError: @retroactive Equatable {
    public static func == (lhs: NetworkError, rhs: NetworkError) -> Bool {
        switch (lhs, rhs) {
        case (.invalidURL, .invalidURL),
             (.rateLimited, .rateLimited),
             (.upgradeRequired, .upgradeRequired),
             (.noConnection, .noConnection),
             (.unknown, .unknown):
            return true
        case (.invalidResponse(let a), .invalidResponse(let b)):
            return a == b
        default:
            return false
        }
    }
}
