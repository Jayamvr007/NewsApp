//
//  BookmarkStore.swift
//  NewsApp
//
//  Created by Jayam Verma on 15/02/26.
//

import CoreData
import Combine

final class BookmarkStore {
    
    static let shared = BookmarkStore()
    
    // Publishes the current list of bookmarked articles so VMs can subscribe
    private(set) var bookmarksPublisher = CurrentValueSubject<[Article], Never>([])
    
    private let coreDataStack: CoreDataStack
    
    init(coreDataStack: CoreDataStack = .shared) {
        self.coreDataStack = coreDataStack
        refreshBookmarks()
    }
    
    // MARK: - Public API
    
    func save(article: Article) {
        let context = coreDataStack.viewContext
        
        // avoid duplicates
        guard !isBookmarked(url: article.url) else { return }
        
        let entity = BookmarkedArticle(context: context)
        entity.title = article.title
        entity.articleDescription = article.description
        entity.url = article.url
        entity.imageURL = article.urlToImage
        entity.publishedAt = article.publishedDate ?? Date()
        entity.sourceName = article.source.name
        entity.author = article.author
        entity.content = article.content
        entity.savedAt = Date()
        
        coreDataStack.saveContext()
        refreshBookmarks()
    }
    
    func remove(url: String) {
        let context = coreDataStack.viewContext
        let request: NSFetchRequest<BookmarkedArticle> = BookmarkedArticle.fetchRequest()
        request.predicate = NSPredicate(format: "url == %@", url)
        
        do {
            let results = try context.fetch(request)
            results.forEach { context.delete($0) }
            coreDataStack.saveContext()
            refreshBookmarks()
        } catch {
            print("Failed to remove bookmark: \(error)")
        }
    }
    
    func isBookmarked(url: String) -> Bool {
        let context = coreDataStack.viewContext
        let request: NSFetchRequest<BookmarkedArticle> = BookmarkedArticle.fetchRequest()
        request.predicate = NSPredicate(format: "url == %@", url)
        
        do {
            let count = try context.count(for: request)
            return count > 0
        } catch {
            return false
        }
    }
    
    func fetchAll() -> [Article] {
        let context = coreDataStack.viewContext
        let request: NSFetchRequest<BookmarkedArticle> = BookmarkedArticle.fetchRequest()
        request.sortDescriptors = [NSSortDescriptor(key: "savedAt", ascending: false)]
        
        do {
            let entities = try context.fetch(request)
            return entities.map { $0.toArticle() }
        } catch {
            print("Failed to fetch bookmarks: \(error)")
            return []
        }
    }
    
    func toggleBookmark(for article: Article) {
        if isBookmarked(url: article.url) {
            remove(url: article.url)
        } else {
            save(article: article)
        }
    }
    
    // MARK: - Private
    
    private func refreshBookmarks() {
        bookmarksPublisher.send(fetchAll())
    }
}

// MARK: - NSManagedObject → Article conversion

extension BookmarkedArticle {
    func toArticle() -> Article {
        Article(
            source: Source(id: nil, name: sourceName ?? "Unknown"),
            author: author,
            title: title ?? "",
            description: articleDescription,
            url: url ?? "",
            urlToImage: imageURL,
            publishedAt: publishedAt?.ISO8601Format() ?? "",
            content: content
        )
    }
}
