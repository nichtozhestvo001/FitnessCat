//
//  UIComponents.swift
//  fitcat
//
//  Created by Stepan Bondarenko on 23.11.2025.
//

import UIKit

// MARK: - Primary Button

class PrimaryButton: UIButton {
    override init(frame: CGRect) {
        super.init(frame: frame)
        setup()
    }
    
    required init?(coder: NSCoder) {
        super.init(coder: coder)
        setup()
    }
    
    private func setup() {
        backgroundColor = DesignSystem.Colors.accentPrimary
        setTitleColor(DesignSystem.Colors.textPrimary, for: .normal)
        titleLabel?.font = DesignSystem.Typography.body()
        titleLabel?.font = UIFont.systemFont(ofSize: 16, weight: .semibold)
        layer.cornerRadius = 24
        heightAnchor.constraint(equalToConstant: 48).isActive = true
    }
    
    override var isHighlighted: Bool {
        didSet {
            alpha = isHighlighted ? 0.8 : 1.0
        }
    }
    
    override var isEnabled: Bool {
        didSet {
            alpha = isEnabled ? 1.0 : 0.4
        }
    }
}

// MARK: - Secondary Button

class SecondaryButton: UIButton {
    override init(frame: CGRect) {
        super.init(frame: frame)
        setup()
    }
    
    required init?(coder: NSCoder) {
        super.init(coder: coder)
        setup()
    }
    
    private func setup() {
        backgroundColor = .clear
        setTitleColor(DesignSystem.Colors.accentPrimary, for: .normal)
        titleLabel?.font = DesignSystem.Typography.body()
        titleLabel?.font = UIFont.systemFont(ofSize: 16, weight: .semibold)
        layer.cornerRadius = 24
        layer.borderWidth = 2
        layer.borderColor = DesignSystem.Colors.accentPrimary.cgColor
        heightAnchor.constraint(equalToConstant: 48).isActive = true
    }
    
    override var isHighlighted: Bool {
        didSet {
            alpha = isHighlighted ? 0.8 : 1.0
        }
    }
}

// MARK: - Ghost Button

class GhostButton: UIButton {
    override init(frame: CGRect) {
        super.init(frame: frame)
        setup()
    }
    
    required init?(coder: NSCoder) {
        super.init(coder: coder)
        setup()
    }
    
    private func setup() {
        backgroundColor = .clear
        setTitleColor(DesignSystem.Colors.textSecondary, for: .normal)
        titleLabel?.font = DesignSystem.Typography.body()
    }
}

// MARK: - Card View

class CardView: UIView {
    override init(frame: CGRect) {
        super.init(frame: frame)
        setup()
    }
    
    required init?(coder: NSCoder) {
        super.init(coder: coder)
        setup()
    }
    
    private func setup() {
        backgroundColor = DesignSystem.Colors.cardBackground
        layer.cornerRadius = 22
    }
}

// MARK: - Gradient View

class GradientView: UIView {
    private var gradientLayer: CAGradientLayer?
    
    override init(frame: CGRect) {
        super.init(frame: frame)
        setup()
    }
    
    required init?(coder: NSCoder) {
        super.init(coder: coder)
        setup()
    }
    
    private func setup() {
        backgroundColor = .clear
    }
    
    override func layoutSubviews() {
        super.layoutSubviews()
        updateGradient()
    }
    
    private func updateGradient() {
        gradientLayer?.removeFromSuperlayer()
        let gradient = DesignSystem.createTopGradient(frame: bounds)
        layer.insertSublayer(gradient, at: 0)
        gradientLayer = gradient
    }
}

