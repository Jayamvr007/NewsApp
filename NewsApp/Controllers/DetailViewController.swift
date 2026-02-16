//
//  DetailViewController.swift
//  NewsApp
//
//  Created by Jayam Verma on 15/02/26.
//

import UIKit
import SafariServices
import Combine

class DetailViewController: UIViewController {
    
    var article: Article! // injected before push
    private var viewModel: DetailViewModel!
    private var cancellables = Set<AnyCancellable>()
    
    // MARK: - UI Elements
    
    private let scrollView: UIScrollView = {
        let sv = UIScrollView()
        sv.translatesAutoresizingMaskIntoConstraints = false
        sv.alwaysBounceVertical = true
        return sv
    }()
    
    private let contentStack: UIStackView = {
        let stack = UIStackView()
        stack.axis = .vertical
        stack.spacing = 12
        stack.alignment = .fill
        stack.distribution = .fill
        stack.translatesAutoresizingMaskIntoConstraints = false
        return stack
    }()
    
    private let articleImageView: UIImageView = {
        let iv = UIImageView()
        iv.contentMode = .scaleAspectFill
        iv.clipsToBounds = true
        iv.backgroundColor = .secondarySystemBackground
        iv.translatesAutoresizingMaskIntoConstraints = false
        return iv
    }()
    
    private let titleLabel: UILabel = {
        let label = UILabel()
        label.font = .preferredFont(forTextStyle: .title2)
        label.numberOfLines = 0
        label.adjustsFontForContentSizeCategory = true
        return label
    }()
    
    private let sourceLabel: UILabel = {
        let label = UILabel()
        label.font = .preferredFont(forTextStyle: .subheadline)
        label.textColor = .secondaryLabel
        label.adjustsFontForContentSizeCategory = true
        return label
    }()
    
    private let authorLabel: UILabel = {
        let label = UILabel()
        label.font = .preferredFont(forTextStyle: .caption1)
        label.textColor = .tertiaryLabel
        label.adjustsFontForContentSizeCategory = true
        return label
    }()
    
    private let separatorView: UIView = {
        let view = UIView()
        view.backgroundColor = .separator
        view.translatesAutoresizingMaskIntoConstraints = false
        return view
    }()
    
    private let contentLabel: UILabel = {
        let label = UILabel()
        label.font = .preferredFont(forTextStyle: .body)
        label.numberOfLines = 0
        label.adjustsFontForContentSizeCategory = true
        return label
    }()
    
    private let readMoreButton: UIButton = {
        let button = UIButton(type: .system)
        button.setTitle("  Read Full Article", for: .normal)
        button.setImage(UIImage(systemName: "safari"), for: .normal)
        button.titleLabel?.font = .preferredFont(forTextStyle: .headline)
        button.tintColor = .white
        button.backgroundColor = .systemBlue
        button.layer.cornerRadius = 12
        button.translatesAutoresizingMaskIntoConstraints = false
        return button
    }()
    
    private let commentsSeparator: UIView = {
        let view = UIView()
        view.backgroundColor = .separator
        view.translatesAutoresizingMaskIntoConstraints = false
        return view
    }()
    
    private let commentsHeaderLabel: UILabel = {
        let label = UILabel()
        label.font = .preferredFont(forTextStyle: .headline)
        label.textColor = .label
        label.adjustsFontForContentSizeCategory = true
        return label
    }()
    
    private let commentsTableView: UITableView = {
        let tv = UITableView(frame: .zero, style: .plain)
        tv.isScrollEnabled = false // nested inside scrollView
        tv.separatorStyle = .none
        tv.backgroundColor = .clear
        tv.estimatedRowHeight = 80
        tv.rowHeight = UITableView.automaticDimension
        tv.translatesAutoresizingMaskIntoConstraints = false
        return tv
    }()
    
    // MARK: - Lifecycle
    
    override func viewDidLoad() {
        super.viewDidLoad()
        
        viewModel = DetailViewModel(article: article)
        
        view.backgroundColor = .systemBackground
        navigationItem.largeTitleDisplayMode = .never
        
        setupLayout()
        setupToolbar()
        setupCommentsTable()
        configureUI()
        bindViewModel()
        
        viewModel.loadComments()
    }
    
    // MARK: - Layout
    
    private func setupLayout() {
        view.addSubview(scrollView)
        scrollView.addSubview(contentStack)
        
        NSLayoutConstraint.activate([
            scrollView.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor),
            scrollView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            scrollView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            scrollView.bottomAnchor.constraint(equalTo: view.safeAreaLayoutGuide.bottomAnchor),
        ])
        
        NSLayoutConstraint.activate([
            contentStack.topAnchor.constraint(equalTo: scrollView.contentLayoutGuide.topAnchor),
            contentStack.leadingAnchor.constraint(equalTo: scrollView.contentLayoutGuide.leadingAnchor, constant: 16),
            contentStack.trailingAnchor.constraint(equalTo: scrollView.contentLayoutGuide.trailingAnchor, constant: -16),
            contentStack.bottomAnchor.constraint(equalTo: scrollView.contentLayoutGuide.bottomAnchor, constant: -20),
            contentStack.widthAnchor.constraint(equalTo: scrollView.frameLayoutGuide.widthAnchor, constant: -32),
        ])
        
        contentStack.addArrangedSubview(articleImageView)
        contentStack.addArrangedSubview(titleLabel)
        contentStack.addArrangedSubview(sourceLabel)
        contentStack.addArrangedSubview(authorLabel)
        contentStack.addArrangedSubview(separatorView)
        contentStack.addArrangedSubview(contentLabel)
        
        let buttonContainer = UIView()
        buttonContainer.addSubview(readMoreButton)
        NSLayoutConstraint.activate([
            readMoreButton.topAnchor.constraint(equalTo: buttonContainer.topAnchor, constant: 8),
            readMoreButton.leadingAnchor.constraint(equalTo: buttonContainer.leadingAnchor),
            readMoreButton.trailingAnchor.constraint(equalTo: buttonContainer.trailingAnchor),
            readMoreButton.bottomAnchor.constraint(equalTo: buttonContainer.bottomAnchor),
            readMoreButton.heightAnchor.constraint(equalToConstant: 50),
        ])
        contentStack.addArrangedSubview(buttonContainer)
        
        articleImageView.heightAnchor.constraint(equalToConstant: 220).isActive = true
        separatorView.heightAnchor.constraint(equalToConstant: 1).isActive = true
        
        contentStack.setCustomSpacing(16, after: articleImageView)
        contentStack.setCustomSpacing(20, after: separatorView)
        
        readMoreButton.addTarget(self, action: #selector(readMoreTapped), for: .touchUpInside)
        
        // comments section
        commentsSeparator.heightAnchor.constraint(equalToConstant: 1).isActive = true
        contentStack.addArrangedSubview(commentsSeparator)
        contentStack.addArrangedSubview(commentsHeaderLabel)
        
        let commentsContainer = UIView()
        commentsContainer.addSubview(commentsTableView)
        NSLayoutConstraint.activate([
            commentsTableView.topAnchor.constraint(equalTo: commentsContainer.topAnchor),
            commentsTableView.leadingAnchor.constraint(equalTo: commentsContainer.leadingAnchor),
            commentsTableView.trailingAnchor.constraint(equalTo: commentsContainer.trailingAnchor),
            commentsTableView.bottomAnchor.constraint(equalTo: commentsContainer.bottomAnchor),
        ])
        contentStack.addArrangedSubview(commentsContainer)
        
        contentStack.setCustomSpacing(20, after: readMoreButton.superview ?? readMoreButton)
    }
    
    private func setupCommentsTable() {
        commentsTableView.register(CommentCell.self, forCellReuseIdentifier: CommentCell.reuseID)
        commentsTableView.dataSource = self
        // KVO to resize the embedded table as its content changes
        commentsTableView.addObserver(self, forKeyPath: "contentSize", options: .new, context: nil)
    }
    
    override func observeValue(forKeyPath keyPath: String?, of object: Any?, change: [NSKeyValueChangeKey : Any]?, context: UnsafeMutableRawPointer?) {
        if keyPath == "contentSize", let tableView = object as? UITableView {
            tableView.constraints.first(where: { $0.firstAttribute == .height })?.isActive = false
            tableView.heightAnchor.constraint(equalToConstant: tableView.contentSize.height).isActive = true
        }
    }
    
    deinit {
        commentsTableView.removeObserver(self, forKeyPath: "contentSize")
    }
    
    // MARK: - Toolbar
    
    private func setupToolbar() {
        let bookmarkItem = UIBarButtonItem(
            image: UIImage(systemName: "bookmark"),
            style: .plain,
            target: self,
            action: #selector(bookmarkTapped)
        )
        bookmarkItem.tag = 100
        
        let shareItem = UIBarButtonItem(
            image: UIImage(systemName: "square.and.arrow.up"),
            style: .plain,
            target: self,
            action: #selector(shareTapped)
        )
        
        navigationItem.rightBarButtonItems = [shareItem, bookmarkItem]
    }
    
    private func configureUI() {
        titleLabel.text = viewModel.article.title
        sourceLabel.text = "\(viewModel.article.source.name)  •  \(viewModel.formattedDate)"
        
        if let author = viewModel.article.author, !author.isEmpty {
            authorLabel.text = "By \(author)"
        } else {
            authorLabel.isHidden = true
        }
        
        contentLabel.text = viewModel.displayContent
        
        ImageLoader.shared.loadImage(from: viewModel.article.urlToImage)
            .sink { [weak self] image in
                if let image = image {
                    self?.articleImageView.image = image
                } else {
                    self?.articleImageView.image = UIImage(systemName: "photo.fill")
                    self?.articleImageView.tintColor = .tertiaryLabel
                    self?.articleImageView.contentMode = .scaleAspectFit
                }
            }
            .store(in: &cancellables)
    }
    
    // MARK: - Bindings
    
    private func bindViewModel() {
        viewModel.$isBookmarked
            .receive(on: DispatchQueue.main)
            .sink { [weak self] bookmarked in
                guard let self = self else { return }
                let imageName = bookmarked ? "bookmark.fill" : "bookmark"
                if let bookmarkItem = self.navigationItem.rightBarButtonItems?.first(where: { $0.tag == 100 }) {
                    bookmarkItem.image = UIImage(systemName: imageName)
                    bookmarkItem.tintColor = bookmarked ? .systemOrange : .systemBlue
                }
            }
            .store(in: &cancellables)
        
        viewModel.$comments
            .receive(on: DispatchQueue.main)
            .sink { [weak self] comments in
                self?.commentsHeaderLabel.text = "💬 Comments (\(comments.count))"
                self?.commentsTableView.reloadData()
            }
            .store(in: &cancellables)
    }
    
    // MARK: - Actions
    
    @objc private func bookmarkTapped() {
        viewModel.toggleBookmark()
        
        let generator = UIImpactFeedbackGenerator(style: .medium)
        generator.impactOccurred()
    }
    
    @objc private func shareTapped() {
        guard let url = viewModel.shareURL else { return }
        
        let activityVC = UIActivityViewController(
            activityItems: [article.title, url],
            applicationActivities: nil
        )
        
        // iPad popover
        if let popover = activityVC.popoverPresentationController {
            popover.barButtonItem = navigationItem.rightBarButtonItems?.first
        }
        
        present(activityVC, animated: true)
    }
    
    @objc private func readMoreTapped() {
        guard let url = viewModel.safariURL else { return }
        
        let config = SFSafariViewController.Configuration()
        config.entersReaderIfAvailable = true
        
        let safariVC = SFSafariViewController(url: url, configuration: config)
        safariVC.preferredControlTintColor = .systemBlue
        present(safariVC, animated: true)
    }
}

// MARK: - UITableViewDataSource

extension DetailViewController: UITableViewDataSource {
    
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        viewModel.comments.count
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        guard let cell = tableView.dequeueReusableCell(
            withIdentifier: CommentCell.reuseID,
            for: indexPath
        ) as? CommentCell else {
            return UITableViewCell()
        }
        
        cell.configure(with: viewModel.comments[indexPath.row])
        return cell
    }
}
