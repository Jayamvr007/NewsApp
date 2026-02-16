//
//  TrendingManager.swift
//  NewsApp
//
//  Created by Jayam Verma on 16/02/26.
//

import Foundation
import Combine

/// Tracks how many times each article has been opened.
/// Persists to UserDefaults so it survives app restarts.
final class TrendingManager {
    
    static let shared = TrendingManager()
    
    private let defaults = UserDefaults.standard
    private let viewCountsKey = "article_view_counts"
    
    /// Minimum views before we consider something trending
    static let trendingThreshold = 2

    @Published private(set) var viewCounts: [String: Int] = [:]
    
    private init() {
        viewCounts = defaults.dictionary(forKey: viewCountsKey) as? [String: Int] ?? [:]
    }
    
    func recordView(for articleURL: String) {
        var counts = viewCounts
        counts[articleURL, default: 0] += 1
        viewCounts = counts
        defaults.set(counts, forKey: viewCountsKey)
    }
    
    func viewCount(for articleURL: String) -> Int {
        viewCounts[articleURL, default: 0]
    }
    
    func isTrending(articleURL: String) -> Bool {
        viewCount(for: articleURL) >= TrendingManager.trendingThreshold
    }
    
    func topTrendingURLs(limit: Int = 10) -> [String] {
        viewCounts
            .sorted { $0.value > $1.value }
            .prefix(limit)
            .filter { $0.value >= TrendingManager.trendingThreshold }
            .map { $0.key }
    }
    
    /// Prevents the dictionary from growing forever
    func pruneIfNeeded(maxEntries: Int = 200) {
        guard viewCounts.count > maxEntries else { return }
        let sorted = viewCounts.sorted { $0.value > $1.value }
        let kept = Dictionary(uniqueKeysWithValues: Array(sorted.prefix(maxEntries)))
        viewCounts = kept
        defaults.set(kept, forKey: viewCountsKey)
    }
}
