//
//  BookmarksViewController.swift
//  NewsApp
//
//  Created by Jayam Verma on 15/02/26.
//

import UIKit
import Combine

class BookmarksViewController: UIViewController {
    
    @IBOutlet weak var tableView: UITableView!
    @IBOutlet weak var emptyStateLabel: UILabel!
    
    private let viewModel = BookmarksViewModel()
    private let bookmarkStore = BookmarkStore.shared
    private var cancellables = Set<AnyCancellable>()
    
    // MARK: - Lifecycle
    
    override func viewDidLoad() {
        super.viewDidLoad()
        
        title = "Bookmarks"
        navigationController?.navigationBar.prefersLargeTitles = true
        
        setupTableView()
        setupEmptyState()
        bindViewModel()
    }
    
    private func setupTableView() {
        tableView.register(ArticleTableViewCell.self, forCellReuseIdentifier: AppConstants.CellID.articleCell)
        tableView.delegate = self
        tableView.dataSource = self
        tableView.estimatedRowHeight = 120
        tableView.rowHeight = UITableView.automaticDimension
    }
    
    private func setupEmptyState() {
        emptyStateLabel.text = "No bookmarked articles yet.\nTap the bookmark icon on any article to save it here."
        emptyStateLabel.textColor = .tertiaryLabel
        emptyStateLabel.font = .preferredFont(forTextStyle: .body)
        emptyStateLabel.textAlignment = .center
        emptyStateLabel.numberOfLines = 0
    }
    
    // MARK: - Bindings
    
    private func bindViewModel() {
        viewModel.$bookmarks
            .receive(on: DispatchQueue.main)
            .sink { [weak self] _ in
                self?.tableView.reloadData()
            }
            .store(in: &cancellables)
        
        viewModel.$isEmpty
            .receive(on: DispatchQueue.main)
            .sink { [weak self] empty in
                self?.emptyStateLabel.isHidden = !empty
                self?.tableView.isHidden = empty
            }
            .store(in: &cancellables)
    }
    
    override func prepare(for segue: UIStoryboardSegue, sender: Any?) {
        if segue.identifier == AppConstants.Segue.showDetailFromBookmarks,
           let detailVC = segue.destination as? DetailViewController,
           let article = sender as? Article {
            detailVC.article = article
        }
    }
}

// MARK: - UITableViewDataSource

extension BookmarksViewController: UITableViewDataSource {
    
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        viewModel.bookmarks.count
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        guard let cell = tableView.dequeueReusableCell(
            withIdentifier: AppConstants.CellID.articleCell,
            for: indexPath
        ) as? ArticleTableViewCell else {
            return UITableViewCell()
        }
        
        let article = viewModel.bookmarks[indexPath.row]
        cell.configure(with: article, isBookmarked: true)
        
        cell.onBookmarkTapped = { [weak self] in
            self?.bookmarkStore.toggleBookmark(for: article)
        }
        
        return cell
    }
}

// MARK: - UITableViewDelegate

extension BookmarksViewController: UITableViewDelegate {
    
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        let article = viewModel.bookmarks[indexPath.row]
        TrendingManager.shared.recordView(for: article.url)
        performSegue(withIdentifier: AppConstants.Segue.showDetailFromBookmarks, sender: article)
    }
    
    func tableView(
        _ tableView: UITableView,
        trailingSwipeActionsConfigurationForRowAt indexPath: IndexPath
    ) -> UISwipeActionsConfiguration? {
        let removeAction = UIContextualAction(style: .destructive, title: "Remove") { [weak self] _, _, completionHandler in
            self?.viewModel.removeBookmark(at: indexPath.row)
            completionHandler(true)
        }
        removeAction.image = UIImage(systemName: "bookmark.slash")
        
        return UISwipeActionsConfiguration(actions: [removeAction])
    }
}
