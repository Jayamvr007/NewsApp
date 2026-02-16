//
//  Comment.swift
//  NewsApp
//
//  Created by Jayam Verma on 16/02/26.
//

import Foundation

struct Comment: Identifiable {
    let id: String
    let author: String
    let avatarSymbol: String
    let text: String
    let date: Date
    
    var timeAgo: String {
        let formatter = RelativeDateTimeFormatter()
        formatter.unitsStyle = .abbreviated
        return formatter.localizedString(for: date, relativeTo: Date())
    }
}
