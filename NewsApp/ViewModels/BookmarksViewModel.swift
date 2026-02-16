//
//  BookmarksViewModel.swift
//  NewsApp
//
//  Created by Jayam Verma on 15/02/26.
//

import Foundation
import Combine

final class BookmarksViewModel {
    
    @Published private(set) var bookmarks: [Article] = []
    @Published private(set) var isEmpty: Bool = true
    
    private let bookmarkStore: BookmarkStore
    private var cancellables = Set<AnyCancellable>()
    
    init(bookmarkStore: BookmarkStore = .shared) {
        self.bookmarkStore = bookmarkStore
        
        // Subscribe to bookmark changes from the store
        bookmarkStore.bookmarksPublisher
            .sink { [weak self] articles in
                self?.bookmarks = articles
                self?.isEmpty = articles.isEmpty
            }
            .store(in: &cancellables)
    }
    
    func removeBookmark(at index: Int) {
        guard index < bookmarks.count else { return }
        let article = bookmarks[index]
        bookmarkStore.remove(url: article.url)
    }
}
