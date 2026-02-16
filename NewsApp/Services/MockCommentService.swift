//
//  MockCommentService.swift
//  NewsApp
//
//  Created by Jayam Verma on 16/02/26.
//

import Foundation

// TODO: swap this out for a real API when the backend is ready
final class MockCommentService {
    
    static let shared = MockCommentService()
    private init() {}
    
    private let authors: [(name: String, avatar: String)] = [
        ("Alex Johnson", "person.circle.fill"),
        ("Sarah Miller", "person.circle.fill"),
        ("David Chen", "person.circle.fill"),
        ("Emma Wilson", "person.circle.fill"),
        ("James Brown", "person.circle.fill"),
        ("Priya Sharma", "person.circle.fill"),
        ("Michael Lee", "person.circle.fill"),
        ("Sofia Garcia", "person.circle.fill"),
        ("Ryan O'Brien", "person.circle.fill"),
        ("Aisha Patel", "person.circle.fill"),
    ]
    
    private let commentTexts: [String] = [
        "Great article! Very informative and well-written.",
        "Thanks for sharing this. Really eye-opening.",
        "I had no idea about this. Fascinating read!",
        "This is exactly what I was looking for. Shared with my team.",
        "Interesting perspective. I wonder what comes next.",
        "Well researched piece. The details really make a difference.",
        "I've been following this story closely. Good to see an update.",
        "Can someone explain the implications of this further?",
        "This needs more attention. Important topic.",
        "Balanced reporting — appreciate seeing both sides.",
        "The data in this article is quite compelling.",
        "I disagree with some points, but overall a solid article.",
        "Been waiting for coverage on this topic. Nice work!",
        "My takeaway: things are changing fast in this space.",
        "Bookmarking this for later reference. Quality content.",
    ]
    
    /// Uses the article URL hash as a seed so comments are consistent per article
    func fetchComments(for articleURL: String) -> [Comment] {
        let seed = abs(articleURL.hashValue)
        let commentCount = (seed % 4) + 3 // 3–6 comments
        
        var comments: [Comment] = []
        for i in 0..<commentCount {
            let authorIndex = (seed + i * 7) % authors.count
            let textIndex = (seed + i * 13) % commentTexts.count
            let hoursAgo = Double((i + 1) * (seed % 5 + 1))
            
            comments.append(Comment(
                id: "\(articleURL)-comment-\(i)",
                author: authors[authorIndex].name,
                avatarSymbol: authors[authorIndex].avatar,
                text: commentTexts[textIndex],
                date: Date().addingTimeInterval(-hoursAgo * 3600)
            ))
        }
        return comments
    }
}
