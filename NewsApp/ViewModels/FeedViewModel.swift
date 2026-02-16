//
//  FeedViewModel.swift
//  NewsApp
//
//  Created by Jayam Verma on 15/02/26.
//

import Foundation
import Combine

final class FeedViewModel {
    
    @Published private(set) var articles: [Article] = []
    @Published private(set) var isLoading = false
    @Published private(set) var errorMessage: String?
    @Published private(set) var hasMorePages = true
    @Published var selectedCategory: String = "general"
    
    private let networkService: NetworkServiceProtocol
    private let cacheStore: ArticleCacheStore
    private var cancellables = Set<AnyCancellable>()
    
    private var currentPage = 1
    private var totalResults = 0
    
    init(
        networkService: NetworkServiceProtocol = NetworkManager.shared,
        cacheStore: ArticleCacheStore = .shared
    ) {
        self.networkService = networkService
        self.cacheStore = cacheStore
        
        // automatically reload when category changes
        $selectedCategory
            .removeDuplicates()
            .sink { [weak self] _ in
                self?.fetchArticles()
            }
            .store(in: &cancellables)
    }
    
    func fetchArticles() {
        currentPage = 1
        articles = []
        hasMorePages = true
        loadPage(currentPage)
    }
    
    func loadNextPage() {
        guard !isLoading, hasMorePages else { return }
        currentPage += 1
        loadPage(currentPage)
    }
    
    // MARK: - Private
    
    private func loadPage(_ page: Int) {
        isLoading = true
        errorMessage = nil
        
        let endpoint = APIEndpoint.topHeadlines(category: selectedCategory, page: page)
        
        networkService.fetchArticles(from: endpoint)
            .sink { [weak self] completion in
                guard let self = self else { return }
                self.isLoading = false
                
                if case .failure(let error) = completion {
                    // stop pagination on API plan limits
                    if case .upgradeRequired = error {
                        self.hasMorePages = false
                    } else if case .rateLimited = error {
                        self.hasMorePages = false
                    }
                    
                    // fall back to cache when network fails
                    let cachedArticles = self.cacheStore.fetchCached(
                        category: self.selectedCategory,
                        page: page
                    )
                    
                    if !cachedArticles.isEmpty {
                        if page == 1 {
                            self.articles = cachedArticles
                        } else {
                            self.articles.append(contentsOf: cachedArticles)
                        }
                        self.errorMessage = "Showing cached articles (offline)"
                    } else if page > 1, case .upgradeRequired = error {
                        // free tier only supports page 1, silently stop paginating
                    } else {
                        self.errorMessage = error.localizedDescription
                    }
                }
            } receiveValue: { [weak self] response in
                guard let self = self else { return }
                
                self.totalResults = response.totalResults
                
                // NewsAPI occasionally returns placeholder "[Removed]" articles
                let validArticles = response.articles.filter { $0.title != "[Removed]" }
                
                if page == 1 {
                    self.articles = validArticles
                } else {
                    self.articles.append(contentsOf: validArticles)
                }
                
                self.hasMorePages = self.articles.count < self.totalResults
                
                self.cacheStore.cacheArticles(validArticles, category: self.selectedCategory, page: page)
            }
            .store(in: &cancellables)
    }
}
