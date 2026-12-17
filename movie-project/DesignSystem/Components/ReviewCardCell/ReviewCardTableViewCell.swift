//
//  ReviewCardTableViewCell.swift
//  movie-project
//
//  Created by Hamzhya on 17/12/2026.
//  Copyright © 2026 Hamzhya. All rights reserved.
//

import UIKit

final class ReviewCardTableViewCell: UITableViewCell {
    static let reuseIdentifier = "ReviewCardTableViewCell"

    @IBOutlet private weak var avatarLabel: UILabel!
    @IBOutlet private weak var authorLabel: UILabel!
    @IBOutlet private weak var dateLabel: UILabel!
    @IBOutlet private weak var ratingContainerView: UIView!
    @IBOutlet private weak var ratingLabel: UILabel!
    @IBOutlet private weak var bodyLabel: UILabel!
    @IBOutlet private weak var readMoreButton: PressableButton!

    var onHeightChange: (() -> Void)?

    private var isExpanded = false
    private var reviewContent = ""

    override func awakeFromNib() {
        super.awakeFromNib()

        selectionStyle = .none
        backgroundColor = .app.reviewBackground
        contentView.backgroundColor = .app.reviewBackground

        avatarLabel.font = .app.label
        avatarLabel.textColor = .app.textPrimary
        avatarLabel.textAlignment = .center
        avatarLabel.backgroundColor = .app.inactiveSurface
        avatarLabel.layer.cornerRadius = 18
        avatarLabel.layer.borderWidth = AppMetrics.border
        avatarLabel.layer.borderColor = UIColor.app.border.cgColor
        avatarLabel.layer.masksToBounds = true

        authorLabel.font = .app.cardTitle
        authorLabel.textColor = .app.textPrimary
        authorLabel.numberOfLines = 1

        dateLabel.font = .app.meta
        dateLabel.textColor = .app.textSecondary
        dateLabel.numberOfLines = 1

        ratingContainerView.backgroundColor = .app.surface
        ratingContainerView.layer.borderWidth = AppMetrics.border
        ratingContainerView.layer.borderColor = UIColor.app.border.cgColor
        ratingContainerView.layer.masksToBounds = true

        ratingLabel.font = .app.label
        ratingLabel.textColor = .app.textPrimary
        ratingLabel.numberOfLines = 1

        bodyLabel.font = .app.body
        bodyLabel.textColor = .app.disabledBackground
        bodyLabel.numberOfLines = 6

        readMoreButton.setTitleColor(.app.secondary, for: .normal)
        readMoreButton.titleLabel?.font = .app.label
        readMoreButton.contentHorizontalAlignment = .leading
    }

    override func layoutSubviews() {
        super.layoutSubviews()
        ratingContainerView.layer.cornerRadius = ratingContainerView.bounds.height / 2
    }

    func configure(review: Review) {
        isExpanded = false
        reviewContent = review.plainContent

        avatarLabel.text = TextFormatting.initials(review.displayName)
        authorLabel.text = review.displayName
        dateLabel.text = TextFormatting.date(review.createdAt)
        dateLabel.isHidden = dateLabel.text == nil

        if let rating = TextFormatting.reviewRating(review.rating) {
            ratingLabel.text = rating
            ratingContainerView.isHidden = false
        } else {
            ratingContainerView.isHidden = true
        }

        bodyLabel.numberOfLines = 6
        bodyLabel.attributedText = attributedBody(reviewContent)
        readMoreButton.isHidden = reviewContent.count <= 320
        readMoreButton.setTitle("READ MORE", for: .normal)
    }

    @IBAction func readMoreTapped(_ sender: Any) {
        guard reviewContent.count > 320 else { return }
        isExpanded.toggle()
        bodyLabel.numberOfLines = isExpanded ? 0 : 6
        readMoreButton.setTitle(isExpanded ? "SHOW LESS" : "READ MORE", for: .normal)
        onHeightChange?()
    }

    private func attributedBody(_ text: String) -> NSAttributedString {
        let paragraph = NSMutableParagraphStyle()
        paragraph.lineSpacing = 4
        return NSAttributedString(
            string: text,
            attributes: [
                .font: UIFont.app.body,
                .foregroundColor: UIColor.app.disabledBackground,
                .paragraphStyle: paragraph
            ]
        )
    }
}
