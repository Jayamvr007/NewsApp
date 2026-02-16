//
//  Article.swift
//  NewsApp
//
//  Created by Jayam Verma on 15/02/26.
//

import Foundation

struct Article: Codable, Hashable {
    let source: Source
    let author: String?
    let title: String
    let description: String?
    let url: String
    let urlToImage: String?
    let publishedAt: String
    let content: String?
    
    // Unique identifier for diffable data source and bookmark checks
    var id: String { url }
    
    var publishedDate: Date? {
        let formatter = ISO8601DateFormatter()
        formatter.formatOptions = [.withInternetDateTime, .withFractionalSeconds]
        if let date = formatter.date(from: publishedAt) {
            return date
        }
        // fallback without fractional seconds
        formatter.formatOptions = [.withInternetDateTime]
        return formatter.date(from: publishedAt)
    }
    
    var displayDate: String {
        guard let date = publishedDate else { return publishedAt }
        return date.relativeFormatted()
    }
    
    // MARK: - Hashable
    
    func hash(into hasher: inout Hasher) {
        hasher.combine(url)
    }
    
    static func == (lhs: Article, rhs: Article) -> Bool {
        lhs.url == rhs.url
    }
}

struct Source: Codable, Hashable {
    let id: String?
    let name: String
}
