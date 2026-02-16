//
//  GraphQLService.swift
//  NewsApp
//
//  Created by Jayam Verma on 16/02/26.
//

import Foundation
import Combine

/// Alternative backend client using GraphQL instead of REST.
/// Conforms to the same protocol as NetworkManager, so it's a drop-in swap.
///
/// Usage: `FeedViewModel(networkService: GraphQLService())`
final class GraphQLService: NetworkServiceProtocol {
    
    private let baseURL: String
    private let session: URLSession
    private let decoder: JSONDecoder
    
    init(baseURL: String = AppConstants.CustomAPI.baseURL, session: URLSession = .shared) {
        self.baseURL = baseURL
        self.session = session
        self.decoder = JSONDecoder()
    }
    
    func fetchArticles(from endpoint: APIEndpoint) -> AnyPublisher<NewsResponse, NetworkError> {
        guard let url = URL(string: baseURL) else {
            return Fail(error: NetworkError.invalidURL).eraseToAnyPublisher()
        }
        
        let query = buildQuery(for: endpoint)
        
        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        request.httpBody = try? JSONSerialization.data(withJSONObject: [
            "query": query.query,
            "variables": query.variables
        ])
        
        return session.dataTaskPublisher(for: request)
            .tryMap { output in
                guard let httpResponse = output.response as? HTTPURLResponse else {
                    throw NetworkError.invalidResponse(statusCode: -1)
                }
                switch httpResponse.statusCode {
                case 200...299: return output.data
                case 429: throw NetworkError.rateLimited
                case 426: throw NetworkError.upgradeRequired
                default: throw NetworkError.invalidResponse(statusCode: httpResponse.statusCode)
                }
            }
            .decode(type: GraphQLResponse.self, decoder: decoder)
            .map { graphQLResponse in
                NewsResponse(
                    status: "ok",
                    totalResults: graphQLResponse.data.articles.count,
                    articles: graphQLResponse.data.articles
                )
            }
            .mapError { error in
                if let networkErr = error as? NetworkError { return networkErr }
                if error is DecodingError { return .decodingFailed(error) }
                if (error as NSError).code == NSURLErrorNotConnectedToInternet
                    || (error as NSError).code == NSURLErrorTimedOut {
                    return .noConnection
                }
                return .requestFailed(error)
            }
            .receive(on: DispatchQueue.main)
            .eraseToAnyPublisher()
    }
    
    // MARK: - Query Builder
    
    private func buildQuery(for endpoint: APIEndpoint) -> (query: String, variables: [String: Any]) {
        switch endpoint {
        case .topHeadlines(let category, let page):
            let query = """
            query GetHeadlines($category: String!, $page: Int!, $pageSize: Int!) {
                articles(category: $category, page: $page, pageSize: $pageSize) {
                    source { id name }
                    author title description url urlToImage publishedAt content
                }
            }
            """
            return (query, ["category": category, "page": page, "pageSize": AppConstants.API.pageSize])
            
        case .searchArticles(let searchQuery, let page):
            let query = """
            query SearchArticles($query: String!, $page: Int!, $pageSize: Int!) {
                searchArticles(query: $query, page: $page, pageSize: $pageSize) {
                    source { id name }
                    author title description url urlToImage publishedAt content
                }
            }
            """
            return (query, ["query": searchQuery, "page": page, "pageSize": AppConstants.API.pageSize])
        }
    }
}

// MARK: - GraphQL response types

struct GraphQLResponse: Decodable {
    let data: GraphQLData
}

struct GraphQLData: Decodable {
    let articles: [Article]
    
    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: DynamicCodingKey.self)
        // the key name varies between queries
        if let articles = try? container.decode([Article].self, forKey: DynamicCodingKey(stringValue: "articles")!) {
            self.articles = articles
        } else if let articles = try? container.decode([Article].self, forKey: DynamicCodingKey(stringValue: "searchArticles")!) {
            self.articles = articles
        } else {
            self.articles = []
        }
    }
}

struct DynamicCodingKey: CodingKey {
    var stringValue: String
    var intValue: Int?
    init?(stringValue: String) { self.stringValue = stringValue }
    init?(intValue: Int) { self.intValue = intValue; self.stringValue = "\(intValue)" }
}
