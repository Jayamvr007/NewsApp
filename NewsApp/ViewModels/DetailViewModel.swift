//
//  DetailViewModel.swift
//  NewsApp
//
//  Created by Jayam Verma on 15/02/26.
//

import Foundation
import Combine

final class DetailViewModel {
    
    let article: Article
    @Published private(set) var isBookmarked: Bool = false
    
    private let bookmarkStore: BookmarkStore
    private var cancellables = Set<AnyCancellable>()
    
    init(article: Article, bookmarkStore: BookmarkStore = .shared) {
        self.article = article
        self.bookmarkStore = bookmarkStore
        self.isBookmarked = bookmarkStore.isBookmarked(url: article.url)
        
        // stay in sync if bookmark toggled from another screen
        bookmarkStore.bookmarksPublisher
            .map { bookmarks in
                bookmarks.contains(where: { $0.url == article.url })
            }
            .assign(to: &$isBookmarked)
    }
    
    func toggleBookmark() {
        bookmarkStore.toggleBookmark(for: article)
    }
    
    var shareURL: URL? {
        URL(string: article.url)
    }
    
    var safariURL: URL? {
        URL(string: article.url)
    }
    
    var formattedDate: String {
        article.displayDate
    }
    
    var displayContent: String {
        guard var content = article.content else {
            return article.description ?? "Full article available at the source."
        }
        
        // strip the "[+NNN chars]" truncation marker from NewsAPI
        if let range = content.range(of: #"\s*\[\+\d+ chars\]"#, options: .regularExpression) {
            content.removeSubrange(range)
        }
        
        return content
    }
    
    // MARK: - Comments
    
    @Published private(set) var comments: [Comment] = []
    
    func loadComments() {
        comments = MockCommentService.shared.fetchComments(for: article.url)
    }
}
