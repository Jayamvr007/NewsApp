//
//  FeedViewModelTests.swift
//  NewsAppTests
//
//  Created by Jayam Verma on 15/02/26.
//

import XCTest
import Combine
@testable import NewsApp

final class FeedViewModelTests: XCTestCase {
    
    private var sut: FeedViewModel!
    private var mockService: MockNetworkService!
    private var cancellables: Set<AnyCancellable>!
    
    override func setUp() {
        super.setUp()
        mockService = MockNetworkService()
        cancellables = []
    }
    
    override func tearDown() {
        sut = nil
        mockService = nil
        cancellables = nil
        super.tearDown()
    }
    
    // MARK: - Tests
    
    func testFetchArticles_success_populatesArticles() {
        // Given
        let articles = [
            Article.stub(title: "First", url: "https://example.com/1"),
            Article.stub(title: "Second", url: "https://example.com/2")
        ]
        mockService.mockResponse = .stub(articles: articles)
        
        let expectation = expectation(description: "articles loaded")
        
        // Subscribe BEFORE creating the VM so we don't miss emissions
        // We create the VM after setting up the subscription
        
        // When
        sut = FeedViewModel(networkService: mockService)
        
        sut.$articles
            .dropFirst() // skip initial empty
            .sink { loadedArticles in
                // Then
                XCTAssertEqual(loadedArticles.count, 2)
                XCTAssertEqual(loadedArticles[0].title, "First")
                XCTAssertEqual(loadedArticles[1].title, "Second")
                expectation.fulfill()
            }
            .store(in: &cancellables)
        
        wait(for: [expectation], timeout: 5)
    }
    
    func testFetchArticles_failure_setsErrorMessage() {
        // Given
        mockService.mockError = .noConnection
        
        let expectation = expectation(description: "error received")
        
        // When
        sut = FeedViewModel(networkService: mockService)
        
        sut.$errorMessage
            .compactMap { $0 }
            .sink { message in
                XCTAssertFalse(message.isEmpty)
                expectation.fulfill()
            }
            .store(in: &cancellables)
        
        wait(for: [expectation], timeout: 5)
    }
    
    func testFetchArticles_filtersRemovedArticles() {
        // Given
        let articles = [
            Article.stub(title: "Real Article", url: "https://example.com/1"),
            Article.stub(title: "[Removed]", url: "https://example.com/2")
        ]
        mockService.mockResponse = .stub(articles: articles)
        
        let expectation = expectation(description: "filtered articles")
        
        // When
        sut = FeedViewModel(networkService: mockService)
        
        sut.$articles
            .dropFirst()
            .sink { filtered in
                XCTAssertEqual(filtered.count, 1)
                XCTAssertEqual(filtered[0].title, "Real Article")
                expectation.fulfill()
            }
            .store(in: &cancellables)
        
        wait(for: [expectation], timeout: 5)
    }
    
    func testCategoryChange_reloadsArticles() {
        // Given
        let articles = [Article.stub()]
        mockService.mockResponse = .stub(articles: articles)
        sut = FeedViewModel(networkService: mockService)
        
        let expectation = expectation(description: "category changed")
        
        // Wait for initial load, then switch category
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.0) {
            self.mockService.fetchCallCount = 0
            self.sut.selectedCategory = "technology"
            
            DispatchQueue.main.asyncAfter(deadline: .now() + 1.0) {
                XCTAssertGreaterThan(self.mockService.fetchCallCount, 0)
                expectation.fulfill()
            }
        }
        
        wait(for: [expectation], timeout: 5)
    }
}
