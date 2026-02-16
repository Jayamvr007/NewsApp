//
//  ArticleCacheStore.swift
//  NewsApp
//
//  Created by Jayam Verma on 15/02/26.
//

import CoreData

final class ArticleCacheStore {
    
    static let shared = ArticleCacheStore()
    
    private let coreDataStack: CoreDataStack
    
    init(coreDataStack: CoreDataStack = .shared) {
        self.coreDataStack = coreDataStack
    }
    
    // MARK: - Cache articles from a successful API response
    
    func cacheArticles(_ articles: [Article], category: String, page: Int) {
        let context = coreDataStack.newBackgroundContext()
        
        context.perform {
            // Clear previous cache for this category + page combo before saving fresh data
            let deleteRequest: NSFetchRequest<CachedArticle> = CachedArticle.fetchRequest()
            deleteRequest.predicate = NSPredicate(format: "category == %@ AND page == %d", category, page)
            
            if let existing = try? context.fetch(deleteRequest) {
                existing.forEach { context.delete($0) }
            }
            
            for article in articles {
                let entity = CachedArticle(context: context)
                entity.title = article.title
                entity.articleDescription = article.description
                entity.url = article.url
                entity.imageURL = article.urlToImage
                entity.publishedAt = article.publishedDate ?? Date()
                entity.sourceName = article.source.name
                entity.author = article.author
                entity.content = article.content
                entity.category = category
                entity.page = Int16(page)
                entity.cachedAt = Date()
            }
            
            try? context.save()
        }
    }
    
    // MARK: - Fetch cached articles (used when offline)
    
    func fetchCached(category: String, page: Int) -> [Article] {
        let context = coreDataStack.viewContext
        let request: NSFetchRequest<CachedArticle> = CachedArticle.fetchRequest()
        request.predicate = NSPredicate(format: "category == %@ AND page == %d", category, page)
        request.sortDescriptors = [NSSortDescriptor(key: "publishedAt", ascending: false)]
        
        do {
            let entities = try context.fetch(request)
            return entities.map { $0.toArticle() }
        } catch {
            print("Cache fetch error: \(error)")
            return []
        }
    }
    
    // MARK: - Clear stale cache (older than 24 hours)
    
    func clearStaleCache() {
        let context = coreDataStack.newBackgroundContext()
        let cutoff = Date().addingTimeInterval(-AppConstants.Cache.staleDuration)
        
        context.perform {
            let request: NSFetchRequest<CachedArticle> = CachedArticle.fetchRequest()
            request.predicate = NSPredicate(format: "cachedAt < %@", cutoff as NSDate)
            
            if let stale = try? context.fetch(request) {
                stale.forEach { context.delete($0) }
                try? context.save()
            }
        }
    }
}

// MARK: - NSManagedObject → Article conversion

extension CachedArticle {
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
