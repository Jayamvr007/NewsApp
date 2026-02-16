//
//  APIEndpoint.swift
//  NewsApp
//
//  Created by Jayam Verma on 15/02/26.
//

import Foundation

enum APIEndpoint {
    case topHeadlines(category: String, page: Int)
    case searchArticles(query: String, page: Int)
    
    var url: URL? {
        var components = URLComponents(string: AppConstants.API.baseURL)
        
        switch self {
        case .topHeadlines(let category, let page):
            components?.path += "/top-headlines"
            components?.queryItems = [
                URLQueryItem(name: "country", value: "us"),
                URLQueryItem(name: "category", value: category),
                URLQueryItem(name: "page", value: "\(page)"),
                URLQueryItem(name: "pageSize", value: "\(AppConstants.API.pageSize)"),
                URLQueryItem(name: "apiKey", value: AppConstants.API.apiKey)
            ]
            
        case .searchArticles(let query, let page):
            components?.path += "/everything"
            components?.queryItems = [
                URLQueryItem(name: "q", value: query),
                URLQueryItem(name: "language", value: "en"),
                URLQueryItem(name: "sortBy", value: "publishedAt"),
                URLQueryItem(name: "page", value: "\(page)"),
                URLQueryItem(name: "pageSize", value: "\(AppConstants.API.pageSize)"),
                URLQueryItem(name: "apiKey", value: AppConstants.API.apiKey)
            ]
        }
        
        return components?.url
    }
}
