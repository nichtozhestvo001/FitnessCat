//
//  ProfileViewController.swift
//  fitcat
//
//  Created by Stepan Bondarenko on 23.11.2025.
//

import UIKit

class ProfileViewController: UIViewController {
    
    private let storage = StorageService.shared
    private var user: User?
    private var streak: Streak?
    
    private let scrollView: UIScrollView = {
        let sv = UIScrollView()
        sv.translatesAutoresizingMaskIntoConstraints = false
        return sv
    }()
    
    private let contentView = UIView()
    
    override func viewDidLoad() {
        super.viewDidLoad()
        setupUI()
        loadData()
    }
    
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        loadData()
    }
    
    private func setupUI() {
        view.backgroundColor = DesignSystem.Colors.backgroundMain
        title = "Профиль"
        
        view.addSubview(scrollView)
        scrollView.addSubview(contentView)
        
        NSLayoutConstraint.activate([
            scrollView.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor),
            scrollView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            scrollView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            scrollView.bottomAnchor.constraint(equalTo: view.bottomAnchor),
            
            contentView.topAnchor.constraint(equalTo: scrollView.topAnchor),
            contentView.leadingAnchor.constraint(equalTo: scrollView.leadingAnchor),
            contentView.trailingAnchor.constraint(equalTo: scrollView.trailingAnchor),
            contentView.bottomAnchor.constraint(equalTo: scrollView.bottomAnchor),
            contentView.widthAnchor.constraint(equalTo: scrollView.widthAnchor)
        ])
    }
    
    private func loadData() {
        user = storage.loadUser()
        streak = storage.loadStreak()
        updateContent()
    }
    
    private func updateContent() {
        contentView.subviews.forEach { $0.removeFromSuperview() }
        
        guard let user = user else { return }
        
        let stackView = UIStackView()
        stackView.axis = .vertical
        stackView.spacing = 20
        stackView.translatesAutoresizingMaskIntoConstraints = false
        contentView.addSubview(stackView)
        
        // Аватар и имя
        let profileCard = createProfileCard(user: user)
        stackView.addArrangedSubview(profileCard)
        
        // Личные данные
        let personalDataCard = createPersonalDataCard(user: user)
        stackView.addArrangedSubview(personalDataCard)
        
        // Настройки
        let settingsCard = createSettingsCard(user: user)
        stackView.addArrangedSubview(settingsCard)
        
        // Информация
        let infoCard = createInfoCard()
        stackView.addArrangedSubview(infoCard)
        
        NSLayoutConstraint.activate([
            stackView.topAnchor.constraint(equalTo: contentView.topAnchor, constant: 20),
            stackView.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 20),
            stackView.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -20),
            stackView.bottomAnchor.constraint(equalTo: contentView.bottomAnchor, constant: -20)
        ])
    }
    
    private func createProfileCard(user: User) -> UIView {
        let card = CardView()
        card.translatesAutoresizingMaskIntoConstraints = false
        
        let stackView = UIStackView()
        stackView.axis = .horizontal
        stackView.spacing = 16
        stackView.alignment = .center
        stackView.translatesAutoresizingMaskIntoConstraints = false
        card.addSubview(stackView)
        
        // Аватар (эмодзи котика)
        let avatarLabel = UILabel()
        avatarLabel.text = "🐱"
        avatarLabel.font = UIFont.systemFont(ofSize: 60)
        avatarLabel.textAlignment = .center
        avatarLabel.backgroundColor = DesignSystem.Colors.cardBackground
        avatarLabel.layer.cornerRadius = 30
        avatarLabel.clipsToBounds = true
        stackView.addArrangedSubview(avatarLabel)
        
        // Имя
        let nameStackView = UIStackView()
        nameStackView.axis = .vertical
        nameStackView.spacing = 4
        stackView.addArrangedSubview(nameStackView)
        
        let nameLabel = UILabel()
        nameLabel.text = user.name
        nameLabel.font = DesignSystem.Typography.title2()
        nameLabel.textColor = DesignSystem.Colors.textPrimary
        nameStackView.addArrangedSubview(nameLabel)
        
        let editButton = GhostButton()
        editButton.setTitle("Изменить имя", for: .normal)
        editButton.addTarget(self, action: #selector(editNameTapped), for: .touchUpInside)
        nameStackView.addArrangedSubview(editButton)
        
        NSLayoutConstraint.activate([
            stackView.topAnchor.constraint(equalTo: card.topAnchor, constant: 20),
            stackView.leadingAnchor.constraint(equalTo: card.leadingAnchor, constant: 20),
            stackView.trailingAnchor.constraint(equalTo: card.trailingAnchor, constant: -20),
            stackView.bottomAnchor.constraint(equalTo: card.bottomAnchor, constant: -20)
        ])
        
        return card
    }
    
    private func createPersonalDataCard(user: User) -> UIView {
        let card = CardView()
        card.translatesAutoresizingMaskIntoConstraints = false
        
        let stackView = UIStackView()
        stackView.axis = .vertical
        stackView.spacing = 16
        stackView.translatesAutoresizingMaskIntoConstraints = false
        card.addSubview(stackView)
        
        let titleLabel = UILabel()
        titleLabel.text = "Личные данные"
        titleLabel.font = DesignSystem.Typography.title2()
        titleLabel.textColor = DesignSystem.Colors.textPrimary
        stackView.addArrangedSubview(titleLabel)
        
        // Рост
        if let height = user.height {
            let heightRow = createDataRow(title: "Рост", value: "\(height) см")
            stackView.addArrangedSubview(heightRow)
        }
        
        // Вес
        if let weight = user.weight {
            let weightRow = createDataRow(title: "Вес", value: "\(Int(weight)) кг", showEdit: true, action: #selector(editWeightTapped))
            stackView.addArrangedSubview(weightRow)
        }
        
        // Цель
        if let goal = user.goal {
            let goalRow = createDataRow(title: "Цель", value: goal.displayName, showEdit: true, action: #selector(editGoalTapped))
            stackView.addArrangedSubview(goalRow)
        }
        
        // Уровень
        if let level = user.fitnessLevel {
            let levelRow = createDataRow(title: "Уровень", value: level.displayName, showEdit: true, action: #selector(editLevelTapped))
            stackView.addArrangedSubview(levelRow)
        }
        
        NSLayoutConstraint.activate([
            stackView.topAnchor.constraint(equalTo: card.topAnchor, constant: 20),
            stackView.leadingAnchor.constraint(equalTo: card.leadingAnchor, constant: 20),
            stackView.trailingAnchor.constraint(equalTo: card.trailingAnchor, constant: -20),
            stackView.bottomAnchor.constraint(equalTo: card.bottomAnchor, constant: -20)
        ])
        
        return card
    }
    
    private func createDataRow(title: String, value: String, showEdit: Bool = false, action: Selector? = nil) -> UIView {
        let containerView = UIView()
        containerView.translatesAutoresizingMaskIntoConstraints = false
        
        let stackView = UIStackView()
        stackView.axis = .horizontal
        stackView.distribution = .equalSpacing
        stackView.alignment = .center
        stackView.translatesAutoresizingMaskIntoConstraints = false
        containerView.addSubview(stackView)
        
        let titleLabel = UILabel()
        titleLabel.text = title
        titleLabel.font = DesignSystem.Typography.body()
        titleLabel.textColor = DesignSystem.Colors.textSecondary
        stackView.addArrangedSubview(titleLabel)
        
        let valueLabel = UILabel()
        valueLabel.text = value
        valueLabel.font = DesignSystem.Typography.body()
        valueLabel.textColor = DesignSystem.Colors.textPrimary
        stackView.addArrangedSubview(valueLabel)
        
        if showEdit, let action = action {
            let editButton = UIButton(type: .system)
            editButton.setTitle("Изменить", for: .normal)
            editButton.titleLabel?.font = DesignSystem.Typography.caption()
            editButton.setTitleColor(DesignSystem.Colors.accentPrimary, for: .normal)
            editButton.addTarget(self, action: action, for: .touchUpInside)
            stackView.addArrangedSubview(editButton)
        }
        
        NSLayoutConstraint.activate([
            stackView.topAnchor.constraint(equalTo: containerView.topAnchor),
            stackView.leadingAnchor.constraint(equalTo: containerView.leadingAnchor),
            stackView.trailingAnchor.constraint(equalTo: containerView.trailingAnchor),
            stackView.bottomAnchor.constraint(equalTo: containerView.bottomAnchor),
            containerView.heightAnchor.constraint(equalToConstant: 44)
        ])
        
        return containerView
    }
    
    private func createSettingsCard(user: User) -> UIView {
        let card = CardView()
        card.translatesAutoresizingMaskIntoConstraints = false
        
        let stackView = UIStackView()
        stackView.axis = .vertical
        stackView.spacing = 16
        stackView.translatesAutoresizingMaskIntoConstraints = false
        card.addSubview(stackView)
        
        let titleLabel = UILabel()
        titleLabel.text = "Настройки"
        titleLabel.font = DesignSystem.Typography.title2()
        titleLabel.textColor = DesignSystem.Colors.textPrimary
        stackView.addArrangedSubview(titleLabel)
        
        // Дни тренировок
        let workoutDaysRow = createSettingsRow(title: "Дни тренировок", action: #selector(editWorkoutDaysTapped))
        stackView.addArrangedSubview(workoutDaysRow)
        
        // Время уведомлений
        let notificationTimeRow = createSettingsRow(title: "Время уведомлений", action: #selector(editNotificationTimeTapped))
        stackView.addArrangedSubview(notificationTimeRow)
        
        // Сброс прогресса
        let resetRow = createSettingsRow(title: "Сброс прогресса", action: #selector(resetProgressTapped), isDestructive: true)
        stackView.addArrangedSubview(resetRow)
        
        NSLayoutConstraint.activate([
            stackView.topAnchor.constraint(equalTo: card.topAnchor, constant: 20),
            stackView.leadingAnchor.constraint(equalTo: card.leadingAnchor, constant: 20),
            stackView.trailingAnchor.constraint(equalTo: card.trailingAnchor, constant: -20),
            stackView.bottomAnchor.constraint(equalTo: card.bottomAnchor, constant: -20)
        ])
        
        return card
    }
    
    private func createSettingsRow(title: String, action: Selector, isDestructive: Bool = false) -> UIView {
        let containerView = UIView()
        containerView.translatesAutoresizingMaskIntoConstraints = false
        
        let button = UIButton(type: .system)
        button.setTitle(title, for: .normal)
        button.titleLabel?.font = DesignSystem.Typography.body()
        button.setTitleColor(isDestructive ? DesignSystem.Colors.error : DesignSystem.Colors.textPrimary, for: .normal)
        button.contentHorizontalAlignment = .left
        button.addTarget(self, action: action, for: .touchUpInside)
        button.translatesAutoresizingMaskIntoConstraints = false
        containerView.addSubview(button)
        
        NSLayoutConstraint.activate([
            button.topAnchor.constraint(equalTo: containerView.topAnchor),
            button.leadingAnchor.constraint(equalTo: containerView.leadingAnchor),
            button.trailingAnchor.constraint(equalTo: containerView.trailingAnchor),
            button.bottomAnchor.constraint(equalTo: containerView.bottomAnchor),
            containerView.heightAnchor.constraint(equalToConstant: 44)
        ])
        
        return containerView
    }
    
    private func createInfoCard() -> UIView {
        let card = CardView()
        card.translatesAutoresizingMaskIntoConstraints = false
        
        let stackView = UIStackView()
        stackView.axis = .vertical
        stackView.spacing = 12
        stackView.translatesAutoresizingMaskIntoConstraints = false
        card.addSubview(stackView)
        
        let versionLabel = UILabel()
        versionLabel.text = "Версия: 1.0.0"
        versionLabel.font = DesignSystem.Typography.caption()
        versionLabel.textColor = DesignSystem.Colors.textSecondary
        versionLabel.textAlignment = .center
        stackView.addArrangedSubview(versionLabel)
        
        NSLayoutConstraint.activate([
            stackView.topAnchor.constraint(equalTo: card.topAnchor, constant: 16),
            stackView.leadingAnchor.constraint(equalTo: card.leadingAnchor, constant: 20),
            stackView.trailingAnchor.constraint(equalTo: card.trailingAnchor, constant: -20),
            stackView.bottomAnchor.constraint(equalTo: card.bottomAnchor, constant: -16)
        ])
        
        return card
    }
    
    // MARK: - Actions
    
    @objc private func editNameTapped() {
        let alert = UIAlertController(title: "Изменить имя", message: nil, preferredStyle: .alert)
        alert.addTextField { textField in
            textField.text = self.user?.name
            textField.placeholder = "Введите имя"
        }
        
        alert.addAction(UIAlertAction(title: "Сохранить", style: .default) { _ in
            if let textField = alert.textFields?.first, let newName = textField.text, !newName.isEmpty {
                self.user?.name = newName
                if let user = self.user {
                    self.storage.saveUser(user)
                    self.loadData()
                }
            }
        })
        
        alert.addAction(UIAlertAction(title: "Отмена", style: .cancel))
        present(alert, animated: true)
    }
    
    @objc private func editWeightTapped() {
        let alert = UIAlertController(title: "Обновить вес", message: nil, preferredStyle: .alert)
        alert.addTextField { textField in
            textField.text = self.user?.weight.map { String(Int($0)) }
            textField.keyboardType = .decimalPad
            textField.placeholder = "Введите вес (кг)"
        }
        
        alert.addAction(UIAlertAction(title: "Сохранить", style: .default) { _ in
            if let textField = alert.textFields?.first,
               let text = textField.text,
               let weight = Double(text),
               weight >= 30 && weight <= 200 {
                self.user?.weight = weight
                if let user = self.user {
                    self.storage.saveUser(user)
                    self.loadData()
                }
            }
        })
        
        alert.addAction(UIAlertAction(title: "Отмена", style: .cancel))
        present(alert, animated: true)
    }
    
    @objc private func editGoalTapped() {
        let alert = UIAlertController(title: "Изменить цель", message: "Твоя программа будет пересчитана", preferredStyle: .actionSheet)
        
        for goal in Goal.allCases {
            alert.addAction(UIAlertAction(title: goal.displayName, style: .default) { _ in
                self.user?.goal = goal
                if let user = self.user {
                    self.storage.saveUser(user)
                    self.regenerateProgram()
                    self.loadData()
                }
            })
        }
        
        alert.addAction(UIAlertAction(title: "Отмена", style: .cancel))
        present(alert, animated: true)
    }
    
    @objc private func editLevelTapped() {
        let alert = UIAlertController(title: "Изменить уровень", message: "Твоя программа будет пересчитана", preferredStyle: .actionSheet)
        
        for level in FitnessLevel.allCases {
            alert.addAction(UIAlertAction(title: level.displayName, style: .default) { _ in
                self.user?.fitnessLevel = level
                if let user = self.user {
                    self.storage.saveUser(user)
                    self.regenerateProgram()
                    self.loadData()
                }
            })
        }
        
        alert.addAction(UIAlertAction(title: "Отмена", style: .cancel))
        present(alert, animated: true)
    }
    
    @objc private func editWorkoutDaysTapped() {
        guard var user = user else { return }
        
        let alert = UIAlertController(title: "Изменить дни тренировок", message: "Выбери дни (минимум 2, максимум 6)", preferredStyle: .alert)
        
        let dayNames = ["Понедельник", "Вторник", "Среда", "Четверг", "Пятница", "Суббота", "Воскресенье"]
        var selectedDays = Set(user.workoutDays)
        
        // Создаем отдельный экран для выбора дней
        let daysVC = WorkoutDaysSelectionViewController(selectedDays: selectedDays)
        daysVC.onSave = { [weak self] days in
            if days.count >= 2 && days.count <= 6 {
                user.workoutDays = days.sorted()
                self?.storage.saveUser(user)
                self?.regenerateProgram()
                self?.loadData()
            } else {
                let errorAlert = UIAlertController(title: "Ошибка", message: "Выбери от 2 до 6 дней", preferredStyle: .alert)
                errorAlert.addAction(UIAlertAction(title: "OK", style: .default))
                self?.present(errorAlert, animated: true)
            }
        }
        
        let navController = UINavigationController(rootViewController: daysVC)
        present(navController, animated: true)
    }
    
    @objc private func editNotificationTimeTapped() {
        let alert = UIAlertController(title: "Время уведомлений", message: nil, preferredStyle: .actionSheet)
        
        for time in WorkoutTime.allCases {
            alert.addAction(UIAlertAction(title: time.displayName, style: .default) { _ in
                self.user?.workoutTime = time
                if let user = self.user {
                    self.storage.saveUser(user)
                    self.loadData()
                }
            })
        }
        
        alert.addAction(UIAlertAction(title: "Отмена", style: .cancel))
        present(alert, animated: true)
    }
    
    @objc private func resetProgressTapped() {
        let alert = UIAlertController(
            title: "Сброс прогресса",
            message: "Ты уверен? Это действие нельзя отменить.",
            preferredStyle: .alert
        )
        
        alert.addAction(UIAlertAction(title: "Сбросить", style: .destructive) { _ in
            // Сброс стрика
            let emptyStreak = Streak()
            self.storage.saveStreak(emptyStreak)
            
            // Сброс программы
            if let user = self.user {
                let exercises = self.storage.loadExercises()
                let program = WorkoutProgramService.shared.generateProgram(for: user, exercises: exercises)
                self.storage.saveWorkoutProgram(program)
            }
            
            self.loadData()
        })
        
        alert.addAction(UIAlertAction(title: "Отмена", style: .cancel))
        present(alert, animated: true)
    }
    
    private func regenerateProgram() {
        guard let user = user else { return }
        let exercises = storage.loadExercises()
        let program = WorkoutProgramService.shared.generateProgram(for: user, exercises: exercises)
        storage.saveWorkoutProgram(program)
    }
}
