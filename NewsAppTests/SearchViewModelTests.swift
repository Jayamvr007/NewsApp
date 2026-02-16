//
//  SearchViewModelTests.swift
//  NewsAppTests
//
//  Created by Jayam Verma on 15/02/26.
//

import XCTest
import Combine
@testable import NewsApp

final class SearchViewModelTests: XCTestCase {
    
    private var sut: SearchViewModel!
    private var mockService: MockNetworkService!
    private var cancellables: Set<AnyCancellable>!
    
    override func setUp() {
        super.setUp()
        mockService = MockNetworkService()
        sut = SearchViewModel(networkService: mockService)
        cancellables = []
    }
    
    override func tearDown() {
        sut = nil
        mockService = nil
        cancellables = nil
        super.tearDown()
    }
    
    func testSearchQuery_debounced_triggersAfterDelay() {
        // Given
        let articles = [Article.stub(title: "Apple News")]
        mockService.mockResponse = .stub(articles: articles)
        
        let expectation = expectation(description: "debounced search")
        
        sut.$results
            .dropFirst()
            .sink { results in
                if !results.isEmpty {
                    XCTAssertEqual(results[0].title, "Apple News")
                    expectation.fulfill()
                }
            }
            .store(in: &cancellables)
        
        // When
        sut.query = "Apple"
        
        wait(for: [expectation], timeout: 5)
    }
    
    func testEmptyQuery_clearsResults() {
        // Given — first populate with some results
        let articles = [Article.stub()]
        mockService.mockResponse = .stub(articles: articles)
        
        let expectation = expectation(description: "cleared results")
        
        sut.query = "test"
        
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.0) {
            // When
            self.sut.query = ""
            
            DispatchQueue.main.asyncAfter(deadline: .now() + 1.0) {
                // Then
                XCTAssertTrue(self.sut.results.isEmpty)
                expectation.fulfill()
            }
        }
        
        wait(for: [expectation], timeout: 5)
    }
    
    func testSearchError_setsErrorMessage() {
        // Given
        mockService.mockError = .requestFailed(NSError(domain: "", code: -1))
        
        let expectation = expectation(description: "error set")
        
        sut.$errorMessage
            .compactMap { $0 }
            .sink { message in
                XCTAssertFalse(message.isEmpty)
                expectation.fulfill()
            }
            .store(in: &cancellables)
        
        // When
        sut.query = "test"
        
        wait(for: [expectation], timeout: 5)
    }
}
