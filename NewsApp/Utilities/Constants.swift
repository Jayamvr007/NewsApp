//
//  Constants.swift
//  NewsApp
//
//  Created by Jayam Verma on 15/02/26.
//

import Foundation

enum AppConstants {
    
    enum API {
        static let baseURL = "https://newsapi.org/v2"
        static let apiKey = "412fd9f51736425288edc282b0d0d8e9"
        static let pageSize = 20
    }
    
    static let newsCategories = [
        "general", "business", "technology",
        "sports", "health", "science", "entertainment"
    ]
    
    enum Cache {
        static let staleDuration: TimeInterval = 24 * 60 * 60
        static let imageCacheLimit = 100
    }
    
    enum CellID {
        static let articleCell = "ArticleCell"
        static let categoryCell = "CategoryCell"
    }
    
    enum Segue {
        static let showDetail = "showDetail"
        static let showDetailFromSearch = "showDetailFromSearch"
        static let showDetailFromBookmarks = "showDetailFromBookmarks"
    }
    
    enum Notification {
        static let dailyHour = 9
        static let dailyMinute = 0
    }
    
    enum Trending {
        static let viewThreshold = 2
    }
    
    enum DeepLink {
        static let scheme = "newsapp"
        static let articleHost = "article"
    }
    
    enum CustomAPI {
        static let baseURL = "https://your-graphql-backend.com/graphql"
        static let useCustomAPI = false
    }
}
