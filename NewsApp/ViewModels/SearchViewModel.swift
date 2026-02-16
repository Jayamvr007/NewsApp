//
//  SearchViewModel.swift
//  NewsApp
//
//  Created by Jayam Verma on 15/02/26.
//

import Foundation
import Combine

final class SearchViewModel {
    
    @Published var query: String = ""
    @Published private(set) var results: [Article] = []
    @Published private(set) var isLoading = false
    @Published private(set) var errorMessage: String?
    @Published private(set) var hasMorePages = true
    
    private let networkService: NetworkServiceProtocol
    private var cancellables = Set<AnyCancellable>()
    private var searchCancellable: AnyCancellable?
    
    private var currentPage = 1
    private var totalResults = 0
    
    init(networkService: NetworkServiceProtocol = NetworkManager.shared) {
        self.networkService = networkService
        setupDebounce()
    }
    
    private func setupDebounce() {
        $query
            .debounce(for: .milliseconds(400), scheduler: RunLoop.main)
            .removeDuplicates()
            .sink { [weak self] searchText in
                guard let self = self else { return }
                
                let trimmed = searchText.trimmingCharacters(in: .whitespacesAndNewlines)
                if trimmed.isEmpty {
                    self.results = []
                    self.errorMessage = nil
                    return
                }
                
                self.currentPage = 1
                self.results = []
                self.hasMorePages = true
                self.performSearch(query: trimmed, page: 1)
            }
            .store(in: &cancellables)
    }
    
    func loadNextPage() {
        let trimmed = query.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !isLoading, hasMorePages, !trimmed.isEmpty else { return }
        currentPage += 1
        performSearch(query: trimmed, page: currentPage)
    }
    
    private func performSearch(query: String, page: Int) {
        searchCancellable?.cancel()
        
        isLoading = true
        errorMessage = nil
        
        let endpoint = APIEndpoint.searchArticles(query: query, page: page)
        
        searchCancellable = networkService.fetchArticles(from: endpoint)
            .sink { [weak self] completion in
                self?.isLoading = false
                if case .failure(let error) = completion {
                    self?.errorMessage = error.localizedDescription
                }
            } receiveValue: { [weak self] response in
                guard let self = self else { return }
                
                self.totalResults = response.totalResults
                let validArticles = response.articles.filter { $0.title != "[Removed]" }
                
                if page == 1 {
                    self.results = validArticles
                } else {
                    self.results.append(contentsOf: validArticles)
                }
                
                self.hasMorePages = self.results.count < self.totalResults
            }
    }
}
