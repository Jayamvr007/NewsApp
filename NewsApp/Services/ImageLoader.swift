//
//  ImageLoader.swift
//  NewsApp
//
//  Created by Jayam Verma on 15/02/26.
//

import UIKit
import Combine

final class ImageLoader {
    
    static let shared = ImageLoader()
    
    private let cache = NSCache<NSString, UIImage>()
    private var runningRequests = [String: AnyCancellable]()
    
    private init() {
        cache.countLimit = AppConstants.Cache.imageCacheLimit
    }
    
    func loadImage(from urlString: String?) -> AnyPublisher<UIImage?, Never> {
        guard let urlString = urlString, let url = URL(string: urlString) else {
            return Just(nil).eraseToAnyPublisher()
        }
        
        let cacheKey = NSString(string: urlString)
        
        if let cached = cache.object(forKey: cacheKey) {
            return Just(cached).eraseToAnyPublisher()
        }
        
        return URLSession.shared.dataTaskPublisher(for: url)
            .map { UIImage(data: $0.data) }
            .catch { _ in Just(nil) }
            .handleEvents(receiveOutput: { [weak self] image in
                if let image = image {
                    self?.cache.setObject(image, forKey: cacheKey)
                }
            })
            .receive(on: DispatchQueue.main)
            .eraseToAnyPublisher()
    }
    
    func cancelLoad(for urlString: String) {
        runningRequests[urlString]?.cancel()
        runningRequests.removeValue(forKey: urlString)
    }
}
