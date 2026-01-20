//
//  WorkoutDaysSelectionViewController.swift
//  fitcat
//
//  Created by Stepan Bondarenko on 23.11.2025.
//

import UIKit

class WorkoutDaysSelectionViewController: UIViewController {
    
    private var selectedDays: Set<Int>
    var onSave: (([Int]) -> Void)?
    
    private let dayNames = ["Пн", "Вт", "Ср", "Чт", "Пт", "Сб", "Вс"]
    
    init(selectedDays: Set<Int>) {
        self.selectedDays = selectedDays
        super.init(nibName: nil, bundle: nil)
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    override func viewDidLoad() {
        super.viewDidLoad()
        setupUI()
    }
    
    private func setupUI() {
        view.backgroundColor = DesignSystem.Colors.backgroundMain
        title = "Дни тренировок"
        
        navigationItem.leftBarButtonItem = UIBarButtonItem(
            barButtonSystemItem: .cancel,
            target: self,
            action: #selector(cancelTapped)
        )
        
        navigationItem.rightBarButtonItem = UIBarButtonItem(
            barButtonSystemItem: .save,
            target: self,
            action: #selector(saveTapped)
        )
        
        let stackView = UIStackView()
        stackView.axis = .horizontal
        stackView.distribution = .fillEqually
        stackView.spacing = 12
        stackView.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(stackView)
        
        for (index, dayName) in dayNames.enumerated() {
            let button = createDayButton(day: index, title: dayName)
            stackView.addArrangedSubview(button)
        }
        
        let hintLabel = UILabel()
        hintLabel.text = "Выбери от 2 до 6 дней"
        hintLabel.font = DesignSystem.Typography.caption()
        hintLabel.textColor = DesignSystem.Colors.textSecondary
        hintLabel.textAlignment = .center
        hintLabel.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(hintLabel)
        
        NSLayoutConstraint.activate([
            stackView.centerYAnchor.constraint(equalTo: view.centerYAnchor, constant: -40),
            stackView.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 20),
            stackView.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -20),
            
            hintLabel.topAnchor.constraint(equalTo: stackView.bottomAnchor, constant: 20),
            hintLabel.centerXAnchor.constraint(equalTo: view.centerXAnchor)
        ])
    }
    
    private func createDayButton(day: Int, title: String) -> UIButton {
        let button = UIButton(type: .system)
        button.setTitle(title, for: .normal)
        button.titleLabel?.font = DesignSystem.Typography.body()
        button.setTitleColor(DesignSystem.Colors.textPrimary, for: .normal)
        button.backgroundColor = selectedDays.contains(day) ? DesignSystem.Colors.accentPrimary : DesignSystem.Colors.cardBackground
        button.layer.cornerRadius = 20
        button.heightAnchor.constraint(equalToConstant: 50).isActive = true
        button.tag = day
        button.addTarget(self, action: #selector(dayToggled(_:)), for: .touchUpInside)
        return button
    }
    
    @objc private func dayToggled(_ sender: UIButton) {
        let day = sender.tag
        
        if selectedDays.contains(day) {
            selectedDays.remove(day)
            sender.backgroundColor = DesignSystem.Colors.cardBackground
        } else {
            selectedDays.insert(day)
            sender.backgroundColor = DesignSystem.Colors.accentPrimary
        }
    }
    
    @objc private func cancelTapped() {
        dismiss(animated: true)
    }
    
    @objc private func saveTapped() {
        let days = Array(selectedDays).sorted()
        if days.count >= 2 && days.count <= 6 {
            onSave?(days)
            dismiss(animated: true)
        } else {
            let alert = UIAlertController(title: "Ошибка", message: "Выбери от 2 до 6 дней", preferredStyle: .alert)
            alert.addAction(UIAlertAction(title: "OK", style: .default))
            present(alert, animated: true)
        }
    }
}

