//
//  UIViewController+Alerts.swift
//  NewsApp
//
//  Created by Jayam Verma on 15/02/26.
//

import UIKit

extension UIViewController {
    
    func showErrorAlert(_ message: String, retryAction: (() -> Void)? = nil) {
        let alert = UIAlertController(
            title: "Oops",
            message: message,
            preferredStyle: .alert
        )
        
        if let retry = retryAction {
            alert.addAction(UIAlertAction(title: "Retry", style: .default) { _ in
                retry()
            })
        }
        
        alert.addAction(UIAlertAction(title: "OK", style: .cancel))
        present(alert, animated: true)
    }
}
