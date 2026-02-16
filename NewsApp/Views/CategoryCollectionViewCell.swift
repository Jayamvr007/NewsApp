//
//  CategoryCollectionViewCell.swift
//  NewsApp
//
//  Created by Jayam Verma on 15/02/26.
//

import UIKit

class CategoryCollectionViewCell: UICollectionViewCell {
    
    // MARK: - UI Elements (created programmatically, no XIB needed)
    
    let categoryLabel: UILabel = {
        let label = UILabel()
        label.font = .preferredFont(forTextStyle: .subheadline)
        label.textAlignment = .center
        label.adjustsFontForContentSizeCategory = true
        label.translatesAutoresizingMaskIntoConstraints = false
        return label
    }()
    
    // MARK: - Init
    
    override init(frame: CGRect) {
        super.init(frame: frame)
        setupViews()
    }
    
    required init?(coder: NSCoder) {
        super.init(coder: coder)
        setupViews()
    }
    
    // MARK: - Setup
    
    private func setupViews() {
        contentView.layer.cornerRadius = 14
        contentView.clipsToBounds = true
        
        contentView.addSubview(categoryLabel)
        
        NSLayoutConstraint.activate([
            categoryLabel.topAnchor.constraint(equalTo: contentView.topAnchor, constant: 6),
            categoryLabel.bottomAnchor.constraint(equalTo: contentView.bottomAnchor, constant: -6),
            categoryLabel.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 14),
            categoryLabel.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -14)
        ])
        
        applyDeselectedStyle()
    }
    
    func configure(with category: String, isSelected: Bool) {
        categoryLabel.text = category.capitalized
        
        if isSelected {
            applySelectedStyle()
        } else {
            applyDeselectedStyle()
        }
    }
    
    private func applySelectedStyle() {
        contentView.backgroundColor = .systemBlue
        categoryLabel.textColor = .white
    }
    
    private func applyDeselectedStyle() {
        contentView.backgroundColor = .secondarySystemBackground
        categoryLabel.textColor = .label
    }
}
