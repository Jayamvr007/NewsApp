//
//  Date+Formatting.swift
//  NewsApp
//
//  Created by Jayam Verma on 15/02/26.
//

import Foundation

extension Date {
    
    /// Returns a human-readable relative string like "2h ago", "Yesterday", etc.
    func relativeFormatted() -> String {
        let formatter = RelativeDateTimeFormatter()
        formatter.unitsStyle = .abbreviated
        return formatter.localizedString(for: self, relativeTo: Date())
    }
    
    /// Returns a full date string like "Feb 14, 2026"
    func displayFormatted() -> String {
        let formatter = DateFormatter()
        formatter.dateStyle = .medium
        formatter.timeStyle = .none
        return formatter.string(from: self)
    }
}
