//
//  SearchViewController.swift
//  NewsApp
//
//  Created by Jayam Verma on 15/02/26.
//

import UIKit
import Combine

class SearchViewController: UIViewController {
    
    @IBOutlet weak var searchBar: UISearchBar!
    @IBOutlet weak var tableView: UITableView!
    @IBOutlet weak var emptyStateLabel: UILabel!
    
    private let viewModel = SearchViewModel()
    private let bookmarkStore = BookmarkStore.shared
    private var cancellables = Set<AnyCancellable>()
    
    // MARK: - Lifecycle
    
    override func viewDidLoad() {
        super.viewDidLoad()
        
        title = "Search"
        navigationController?.navigationBar.prefersLargeTitles = true
        
        setupSearchBar()
        setupTableView()
        setupEmptyState()
        bindViewModel()
    }
    
    private func setupSearchBar() {
        searchBar.delegate = self
        searchBar.placeholder = "Search news articles..."
        searchBar.searchBarStyle = .minimal
    }
    
    private func setupTableView() {
        tableView.register(ArticleTableViewCell.self, forCellReuseIdentifier: AppConstants.CellID.articleCell)
        tableView.delegate = self
        tableView.dataSource = self
        tableView.estimatedRowHeight = 120
        tableView.rowHeight = UITableView.automaticDimension
        tableView.keyboardDismissMode = .onDrag
    }
    
    private func setupEmptyState() {
        emptyStateLabel.text = "Search for news articles by keyword"
        emptyStateLabel.textColor = .tertiaryLabel
        emptyStateLabel.font = .preferredFont(forTextStyle: .body)
        emptyStateLabel.textAlignment = .center
        emptyStateLabel.numberOfLines = 0
    }
    
    // MARK: - Bindings
    
    private func bindViewModel() {
        viewModel.$results
            .receive(on: DispatchQueue.main)
            .sink { [weak self] results in
                self?.tableView.reloadData()
                self?.emptyStateLabel.isHidden = !results.isEmpty
                self?.tableView.isHidden = results.isEmpty
            }
            .store(in: &cancellables)
        
        viewModel.$isLoading
            .receive(on: DispatchQueue.main)
            .sink { [weak self] loading in
                if loading {
                    self?.searchBar.isLoading = true
                } else {
                    self?.searchBar.isLoading = false
                }
            }
            .store(in: &cancellables)
        
        viewModel.$errorMessage
            .compactMap { $0 }
            .receive(on: DispatchQueue.main)
            .sink { [weak self] message in
                self?.showErrorAlert(message)
            }
            .store(in: &cancellables)
    }
    
    override func prepare(for segue: UIStoryboardSegue, sender: Any?) {
        if segue.identifier == AppConstants.Segue.showDetailFromSearch,
           let detailVC = segue.destination as? DetailViewController,
           let article = sender as? Article {
            detailVC.article = article
        }
    }
}

// MARK: - UISearchBarDelegate

extension SearchViewController: UISearchBarDelegate {
    
    func searchBar(_ searchBar: UISearchBar, textDidChange searchText: String) {
        viewModel.query = searchText
    }
    
    func searchBarSearchButtonClicked(_ searchBar: UISearchBar) {
        searchBar.resignFirstResponder()
    }
    
    func searchBarCancelButtonClicked(_ searchBar: UISearchBar) {
        searchBar.text = nil
        viewModel.query = ""
        searchBar.resignFirstResponder()
    }
}

// MARK: - UITableViewDataSource

extension SearchViewController: UITableViewDataSource {
    
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        viewModel.results.count
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        guard let cell = tableView.dequeueReusableCell(
            withIdentifier: AppConstants.CellID.articleCell,
            for: indexPath
        ) as? ArticleTableViewCell else {
            return UITableViewCell()
        }
        
        let article = viewModel.results[indexPath.row]
        let bookmarked = bookmarkStore.isBookmarked(url: article.url)
        cell.configure(with: article, isBookmarked: bookmarked)
        
        cell.onBookmarkTapped = { [weak self] in
            self?.bookmarkStore.toggleBookmark(for: article)
            tableView.reloadRows(at: [indexPath], with: .none)
        }
        
        return cell
    }
}

// MARK: - UITableViewDelegate

extension SearchViewController: UITableViewDelegate {
    
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        let article = viewModel.results[indexPath.row]
        TrendingManager.shared.recordView(for: article.url)
        performSegue(withIdentifier: AppConstants.Segue.showDetailFromSearch, sender: article)
    }
    
    func scrollViewDidScroll(_ scrollView: UIScrollView) {
        guard scrollView == tableView else { return }
        
        let offsetY = scrollView.contentOffset.y
        let contentHeight = scrollView.contentSize.height
        let frameHeight = scrollView.frame.size.height
        
        if offsetY > contentHeight - frameHeight - 200 {
            viewModel.loadNextPage()
        }
    }
}

// MARK: - UISearchBar Loading Extension

private extension UISearchBar {
    var isLoading: Bool {
        get {
            return searchTextField.leftView is UIActivityIndicatorView
        }
        set {
            if newValue {
                let indicator = UIActivityIndicatorView(style: .medium)
                indicator.startAnimating()
                searchTextField.leftView = indicator
            } else {
                searchTextField.leftView = UIImageView(image: UIImage(systemName: "magnifyingglass"))
                searchTextField.leftView?.tintColor = .tertiaryLabel
            }
        }
    }
}
