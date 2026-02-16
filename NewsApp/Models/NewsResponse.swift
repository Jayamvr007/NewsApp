//
//  NewsResponse.swift
//  NewsApp
//
//  Created by Jayam Verma on 15/02/26.
//

import Foundation

struct NewsResponse: Codable {
    let status: String
    let totalResults: Int
    let articles: [Article]
}
