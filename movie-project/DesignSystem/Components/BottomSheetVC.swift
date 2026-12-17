//
//  BottomSheetVC.swift
//  movie-project
//
//  Created by Hamzhya on 17/12/2026.
//  Copyright © 2026 Hamzhya. All rights reserved.
//

import UIKit

final class BottomSheetDimView: UIView {
    var sheetHeight: CGFloat = 0 {
        didSet { setNeedsLayout() }
    }

    override func layoutSubviews() {
        super.layoutSubviews()

        let maskLayer = CAShapeLayer()
        let path = UIBezierPath(rect: bounds)
        let sheetRect = CGRect(
            x: 0,
            y: bounds.height - sheetHeight,
            width: bounds.width,
            height: sheetHeight
        )
        let cutout = UIBezierPath(
            roundedRect: sheetRect,
            byRoundingCorners: [.topLeft, .topRight],
            cornerRadii: CGSize(width: 16, height: 16)
        )
        path.append(cutout)
        maskLayer.path = path.cgPath
        maskLayer.fillRule = .evenOdd
        layer.mask = maskLayer
    }
}

final class BottomSheetVC: UIViewController, UITableViewDataSource, UITableViewDelegate {
    private let sheetTitle: String
    private let applyTitle: String
    private let options: [String]
    private var selectedIndex: Int?
    private let onApply: ((Int?) -> Void)?
    private let onDismiss: (() -> Void)?

    @IBOutlet private weak var dimView: BottomSheetDimView!
    @IBOutlet private weak var sheetView: UIVisualEffectView!
    @IBOutlet private weak var dragIndicator: UIView!
    @IBOutlet private weak var closeButton: PressableButton!
    @IBOutlet private weak var titleLabel: UILabel!
    @IBOutlet private weak var tableView: UITableView!
    @IBOutlet private weak var applyButton: PressableButton!

    init(
        title: String,
        applyTitle: String = "Apply",
        options: [String],
        selectedIndex: Int? = nil,
        onApply: @escaping (Int?) -> Void,
        onDismiss: (() -> Void)? = nil
    ) {
        self.sheetTitle = title
        self.applyTitle = applyTitle
        self.options = options
        self.selectedIndex = selectedIndex
        self.onApply = onApply
        self.onDismiss = onDismiss
        super.init(nibName: "BottomSheetVC", bundle: nil)
        modalPresentationStyle = .overFullScreen
        modalTransitionStyle = .coverVertical
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    override func viewDidLoad() {
        super.viewDidLoad()
        styleView()
        setupTableView()
    }

    override func viewDidLayoutSubviews() {
        super.viewDidLayoutSubviews()
        dimView.sheetHeight = view.bounds.height / 2
    }

    private func styleView() {
        view.backgroundColor = .clear

        dimView.backgroundColor = UIColor.black.withAlphaComponent(0.18)
        dimView.isUserInteractionEnabled = false

        sheetView.effect = UIBlurEffect(style: .systemUltraThinMaterial)
        sheetView.layer.cornerRadius = 16
        sheetView.layer.cornerCurve = .continuous
        sheetView.layer.maskedCorners = [.layerMinXMinYCorner, .layerMaxXMinYCorner]
        sheetView.clipsToBounds = true

        dragIndicator.backgroundColor = .app.textSecondary
        dragIndicator.layer.cornerRadius = 1

        closeButton.setImage(
            UIImage(
                systemName: "xmark",
                withConfiguration: UIImage.SymbolConfiguration(pointSize: 12, weight: .semibold)
            ),
            for: .normal
        )
        closeButton.tintColor = .app.textPrimary
        closeButton.accessibilityLabel = "Close"

        titleLabel.font = .app.cardTitle
        titleLabel.textColor = .app.textPrimary
        titleLabel.textAlignment = .center
        titleLabel.text = sheetTitle

        applyButton.setTitle(applyTitle, for: .normal)
        applyButton.setTitleColor(.white, for: .normal)
        applyButton.titleLabel?.font = .app.button
        applyButton.backgroundColor = .app.primary
        applyButton.layer.cornerRadius = 12
        applyButton.layer.cornerCurve = .continuous
        applyButton.clipsToBounds = true
    }

    private func setupTableView() {
        tableView.backgroundColor = .clear
        tableView.separatorStyle = .none
        tableView.rowHeight = UITableView.automaticDimension
        tableView.estimatedRowHeight = 52
        tableView.sectionHeaderHeight = 0
        tableView.sectionFooterHeight = 0
        tableView.tableFooterView = UIView()
        tableView.dataSource = self
        tableView.delegate = self
        tableView.register(
            UINib(nibName: "FilterOptionTableViewCell", bundle: nil),
            forCellReuseIdentifier: FilterOptionTableViewCell.reuseIdentifier
        )
    }

    @IBAction func closeTapped(_ sender: Any) {
        onDismiss?()
        dismiss(animated: true)
    }

    @IBAction func applyTapped(_ sender: Any) {
        let index = selectedIndex
        onApply?(index)
        dismiss(animated: true)
    }

    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        options.count
    }

    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        guard let cell = tableView.dequeueReusableCell(
            withIdentifier: FilterOptionTableViewCell.reuseIdentifier,
            for: indexPath
        ) as? FilterOptionTableViewCell else {
            return UITableViewCell()
        }
        cell.configure(
            title: options[indexPath.row],
            isSelected: indexPath.row == selectedIndex
        )
        return cell
    }

    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        selectedIndex = indexPath.row
        tableView.reloadData()
    }
}
