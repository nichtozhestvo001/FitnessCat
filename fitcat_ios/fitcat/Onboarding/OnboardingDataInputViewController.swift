//
//  OnboardingDataInputViewController.swift
//  fitcat
//
//  Created by Stepan Bondarenko on 23.11.2025.
//

import UIKit

class OnboardingDataInputViewController: UIViewController {
    
    private var user = User()
    private var currentStep = 0
    
    private let steps: [OnboardingStep] = [
        .genderAndAge,
        .heightAndWeight,
        .goal,
        .fitnessLevel,
        .workoutDays,
        .workoutTime
    ]
    
    private let scrollView: UIScrollView = {
        let sv = UIScrollView()
        sv.isPagingEnabled = true
        sv.showsHorizontalScrollIndicator = false
        sv.isScrollEnabled = false
        sv.translatesAutoresizingMaskIntoConstraints = false
        return sv
    }()
    
    private let contentView = UIView()
    private var stepViews: [UIView] = []
    private var goalCards: [UIView: Goal] = [:]
    private var levelCards: [UIView: FitnessLevel] = [:]
    private var timeCards: [UIView: WorkoutTime] = [:]
    
    private let nextButton: PrimaryButton = {
        let btn = PrimaryButton()
        btn.setTitle("Дальше", for: .normal)
        btn.isEnabled = false
        btn.translatesAutoresizingMaskIntoConstraints = false
        return btn
    }()
    
    private let backButton: GhostButton = {
        let btn = GhostButton()
        btn.setTitle("Назад", for: .normal)
        btn.translatesAutoresizingMaskIntoConstraints = false
        return btn
    }()
    
    override func viewDidLoad() {
        super.viewDidLoad()
        setupUI()
        setupSteps()
        updateButtons()
    }
    
    private let gradientCardView: GradientView = {
        let view = GradientView()
        view.layer.cornerRadius = 22
        view.clipsToBounds = true
        view.translatesAutoresizingMaskIntoConstraints = false
        return view
    }()
    
    private let catLabel: UILabel = {
        let label = UILabel()
        label.text = "🐱"
        label.font = UIFont.systemFont(ofSize: 80)
        label.textAlignment = .center
        label.translatesAutoresizingMaskIntoConstraints = false
        return label
    }()
    
    private let bubbleLabel: UILabel = {
        let label = UILabel()
        label.font = DesignSystem.Typography.title1()
        label.textColor = DesignSystem.Colors.textPrimary
        label.textAlignment = .center
        label.numberOfLines = 0
        label.translatesAutoresizingMaskIntoConstraints = false
        return label
    }()
    
    private func setupUI() {
        view.backgroundColor = DesignSystem.Colors.backgroundMain
        
        // Градиентная карточка
        view.addSubview(gradientCardView)
        gradientCardView.addSubview(catLabel)
        gradientCardView.addSubview(bubbleLabel)
        
        bubbleLabel.text = getBubbleText(for: currentStep)
        
        view.addSubview(scrollView)
        scrollView.addSubview(contentView)
        view.addSubview(nextButton)
        view.addSubview(backButton)
        
        nextButton.addTarget(self, action: #selector(nextButtonTapped), for: .touchUpInside)
        backButton.addTarget(self, action: #selector(backButtonTapped), for: .touchUpInside)
        
        NSLayoutConstraint.activate([
            gradientCardView.topAnchor.constraint(equalTo: view.topAnchor, constant: 100),
            gradientCardView.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 16),
            gradientCardView.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -16),
            gradientCardView.heightAnchor.constraint(equalToConstant: 300),
            
            catLabel.centerXAnchor.constraint(equalTo: gradientCardView.centerXAnchor),
            catLabel.topAnchor.constraint(equalTo: gradientCardView.topAnchor, constant: 80),
            
            bubbleLabel.topAnchor.constraint(equalTo: catLabel.bottomAnchor, constant: 16),
            bubbleLabel.leadingAnchor.constraint(equalTo: gradientCardView.leadingAnchor, constant: 20),
            bubbleLabel.trailingAnchor.constraint(equalTo: gradientCardView.trailingAnchor, constant: -20),
            bubbleLabel.bottomAnchor.constraint(lessThanOrEqualTo: gradientCardView.bottomAnchor, constant: -20),
            
            scrollView.topAnchor.constraint(equalTo: gradientCardView.bottomAnchor, constant: 20),
            scrollView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            scrollView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            scrollView.bottomAnchor.constraint(equalTo: nextButton.topAnchor, constant: -20),
            
            contentView.topAnchor.constraint(equalTo: scrollView.topAnchor),
            contentView.leadingAnchor.constraint(equalTo: scrollView.leadingAnchor),
            contentView.trailingAnchor.constraint(equalTo: scrollView.trailingAnchor),
            contentView.bottomAnchor.constraint(equalTo: scrollView.bottomAnchor),
            contentView.heightAnchor.constraint(equalTo: scrollView.heightAnchor),
            
            nextButton.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 20),
            nextButton.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -20),
            nextButton.bottomAnchor.constraint(equalTo: view.safeAreaLayoutGuide.bottomAnchor, constant: -20),
            
            backButton.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            backButton.bottomAnchor.constraint(equalTo: nextButton.topAnchor, constant: -12)
        ])
    }
    
    private func setupSteps() {
        contentView.translatesAutoresizingMaskIntoConstraints = false
        
        var previousStep: UIView?
        
        for (index, step) in steps.enumerated() {
            let stepView = createStepView(for: step, index: index)
            contentView.addSubview(stepView)
            stepViews.append(stepView)
            
            NSLayoutConstraint.activate([
                stepView.topAnchor.constraint(equalTo: contentView.topAnchor),
                stepView.bottomAnchor.constraint(equalTo: contentView.bottomAnchor),
                stepView.widthAnchor.constraint(equalTo: scrollView.widthAnchor),
                stepView.heightAnchor.constraint(equalTo: scrollView.heightAnchor)
            ])
            
            if let previous = previousStep {
                stepView.leadingAnchor.constraint(equalTo: previous.trailingAnchor).isActive = true
            } else {
                stepView.leadingAnchor.constraint(equalTo: contentView.leadingAnchor).isActive = true
            }
            
            previousStep = stepView
        }
        
        if let lastStep = stepViews.last {
            lastStep.trailingAnchor.constraint(equalTo: contentView.trailingAnchor).isActive = true
        }
    }
    
    private func createStepView(for step: OnboardingStep, index: Int) -> UIView {
        let containerView = UIView()
        containerView.backgroundColor = DesignSystem.Colors.backgroundMain
        containerView.translatesAutoresizingMaskIntoConstraints = false
        
        switch step {
        case .genderAndAge:
            setupGenderAndAgeStep(in: containerView)
        case .heightAndWeight:
            setupHeightAndWeightStep(in: containerView)
        case .goal:
            setupGoalStep(in: containerView)
        case .fitnessLevel:
            setupFitnessLevelStep(in: containerView)
        case .workoutDays:
            setupWorkoutDaysStep(in: containerView)
        case .workoutTime:
            setupWorkoutTimeStep(in: containerView)
        }
        
        return containerView
    }
    
    // MARK: - Step 1: Gender and Age
    
    private func setupGenderAndAgeStep(in container: UIView) {
        let stackView = UIStackView()
        stackView.axis = .vertical
        stackView.spacing = 30
        stackView.translatesAutoresizingMaskIntoConstraints = false
        container.addSubview(stackView)
        
        // Gender
        let genderLabel = UILabel()
        genderLabel.text = "Пол"
        genderLabel.font = DesignSystem.Typography.title2()
        genderLabel.textColor = DesignSystem.Colors.textPrimary
        stackView.addArrangedSubview(genderLabel)
        
        let genderSegmentedControl = UISegmentedControl(items: ["Мужской", "Женский", "Неважно"])
        genderSegmentedControl.selectedSegmentIndex = UISegmentedControl.noSegment
        genderSegmentedControl.addTarget(self, action: #selector(genderChanged(_:)), for: .valueChanged)
        stackView.addArrangedSubview(genderSegmentedControl)
        
        // Age
        let ageLabel = UILabel()
        ageLabel.text = "Возраст"
        ageLabel.font = DesignSystem.Typography.title2()
        ageLabel.textColor = DesignSystem.Colors.textPrimary
        stackView.addArrangedSubview(ageLabel)
        
        let agePicker = UIPickerView()
        agePicker.delegate = self
        agePicker.dataSource = self
        agePicker.tag = 100 // Тег для идентификации пикера возраста
        self.agePicker = agePicker
        
        let ageTextField = UITextField()
        ageTextField.placeholder = "Выберите возраст"
        ageTextField.textColor = DesignSystem.Colors.textPrimary
        ageTextField.backgroundColor = DesignSystem.Colors.cardBackground
        ageTextField.layer.cornerRadius = 12
        ageTextField.leftView = UIView(frame: CGRect(x: 0, y: 0, width: 16, height: 0))
        ageTextField.leftViewMode = .always
        ageTextField.rightView = UIView(frame: CGRect(x: 0, y: 0, width: 16, height: 0))
        ageTextField.rightViewMode = .always
        ageTextField.inputView = agePicker
        ageTextField.inputAccessoryView = createPickerToolbar(for: ageTextField)
        ageTextField.delegate = self
        ageTextField.tag = 100
        ageTextField.heightAnchor.constraint(equalToConstant: 50).isActive = true
        stackView.addArrangedSubview(ageTextField)
        
        NSLayoutConstraint.activate([
            stackView.centerYAnchor.constraint(equalTo: container.centerYAnchor),
            stackView.leadingAnchor.constraint(equalTo: container.leadingAnchor, constant: 30),
            stackView.trailingAnchor.constraint(equalTo: container.trailingAnchor, constant: -30)
        ])
    }
    
    @objc private func genderChanged(_ sender: UISegmentedControl) {
        switch sender.selectedSegmentIndex {
        case 0: user.gender = .male
        case 1: user.gender = .female
        case 2: user.gender = .other
        default: break
        }
        validateCurrentStep()
    }
    
    
    // MARK: - Step 2: Height and Weight
    
    private var heightPicker: UIPickerView?
    private var weightPicker: UIPickerView?
    private var agePicker: UIPickerView?
    
    private func setupHeightAndWeightStep(in container: UIView) {
        let stackView = UIStackView()
        stackView.axis = .vertical
        stackView.spacing = 30
        stackView.translatesAutoresizingMaskIntoConstraints = false
        container.addSubview(stackView)
        
        // Height
        let heightLabel = UILabel()
        heightLabel.text = "Рост (см)"
        heightLabel.font = DesignSystem.Typography.title2()
        heightLabel.textColor = DesignSystem.Colors.textPrimary
        stackView.addArrangedSubview(heightLabel)
        
        let heightPicker = UIPickerView()
        heightPicker.delegate = self
        heightPicker.dataSource = self
        heightPicker.tag = 200 // Тег для пикера роста
        self.heightPicker = heightPicker
        
        let heightTextField = UITextField()
        heightTextField.placeholder = "Выберите рост"
        heightTextField.textColor = DesignSystem.Colors.textPrimary
        heightTextField.backgroundColor = DesignSystem.Colors.cardBackground
        heightTextField.layer.cornerRadius = 12
        heightTextField.leftView = UIView(frame: CGRect(x: 0, y: 0, width: 16, height: 0))
        heightTextField.leftViewMode = .always
        heightTextField.rightView = UIView(frame: CGRect(x: 0, y: 0, width: 16, height: 0))
        heightTextField.rightViewMode = .always
        heightTextField.inputView = heightPicker
        heightTextField.inputAccessoryView = createPickerToolbar(for: heightTextField)
        heightTextField.delegate = self
        heightTextField.tag = 200
        heightTextField.heightAnchor.constraint(equalToConstant: 50).isActive = true
        stackView.addArrangedSubview(heightTextField)
        
        // Weight
        let weightLabel = UILabel()
        weightLabel.text = "Вес (кг)"
        weightLabel.font = DesignSystem.Typography.title2()
        weightLabel.textColor = DesignSystem.Colors.textPrimary
        stackView.addArrangedSubview(weightLabel)
        
        let weightPicker = UIPickerView()
        weightPicker.delegate = self
        weightPicker.dataSource = self
        weightPicker.tag = 300 // Тег для пикера веса
        self.weightPicker = weightPicker
        
        let weightTextField = UITextField()
        weightTextField.placeholder = "Выберите вес"
        weightTextField.textColor = DesignSystem.Colors.textPrimary
        weightTextField.backgroundColor = DesignSystem.Colors.cardBackground
        weightTextField.layer.cornerRadius = 12
        weightTextField.leftView = UIView(frame: CGRect(x: 0, y: 0, width: 16, height: 0))
        weightTextField.leftViewMode = .always
        weightTextField.rightView = UIView(frame: CGRect(x: 0, y: 0, width: 16, height: 0))
        weightTextField.rightViewMode = .always
        weightTextField.inputView = weightPicker
        weightTextField.inputAccessoryView = createPickerToolbar(for: weightTextField)
        weightTextField.delegate = self
        weightTextField.tag = 300
        weightTextField.heightAnchor.constraint(equalToConstant: 50).isActive = true
        stackView.addArrangedSubview(weightTextField)
        
        NSLayoutConstraint.activate([
            stackView.centerYAnchor.constraint(equalTo: container.centerYAnchor),
            stackView.leadingAnchor.constraint(equalTo: container.leadingAnchor, constant: 30),
            stackView.trailingAnchor.constraint(equalTo: container.trailingAnchor, constant: -30)
        ])
    }
    
    // MARK: - Step 3: Goal
    
    private func setupGoalStep(in container: UIView) {
        let scrollView = UIScrollView()
        scrollView.translatesAutoresizingMaskIntoConstraints = false
        container.addSubview(scrollView)
        
        let stackView = UIStackView()
        stackView.axis = .vertical
        stackView.spacing = 16
        stackView.translatesAutoresizingMaskIntoConstraints = false
        scrollView.addSubview(stackView)
        
        let goals: [(Goal, String)] = [
            (.loseWeight, "Похудеть"),
            (.gainMass, "Набрать массу"),
            (.maintain, "Поддерживать форму"),
            (.health, "Здоровье и активность")
        ]
        
        for (index, (goal, title)) in goals.enumerated() {
            let card = createGoalCard(goal: goal, title: title, index: index)
            stackView.addArrangedSubview(card)
        }
        
        NSLayoutConstraint.activate([
            scrollView.topAnchor.constraint(equalTo: container.topAnchor, constant: 20),
            scrollView.leadingAnchor.constraint(equalTo: container.leadingAnchor),
            scrollView.trailingAnchor.constraint(equalTo: container.trailingAnchor),
            scrollView.bottomAnchor.constraint(equalTo: container.bottomAnchor),
            
            stackView.topAnchor.constraint(equalTo: scrollView.topAnchor),
            stackView.leadingAnchor.constraint(equalTo: scrollView.leadingAnchor, constant: 20),
            stackView.trailingAnchor.constraint(equalTo: scrollView.trailingAnchor, constant: -20),
            stackView.bottomAnchor.constraint(equalTo: scrollView.bottomAnchor),
            stackView.widthAnchor.constraint(equalTo: scrollView.widthAnchor, constant: -40)
        ])
    }
    
    private func createGoalCard(goal: Goal, title: String, index: Int) -> UIView {
        let card = CardView()
        card.translatesAutoresizingMaskIntoConstraints = false
        card.heightAnchor.constraint(equalToConstant: 56).isActive = true
        card.tag = index // Используем индекс для идентификации
        
        let tapGesture = UITapGestureRecognizer(target: self, action: #selector(goalSelected(_:)))
        card.addGestureRecognizer(tapGesture)
        
        // Сохраняем цель в словарь
        goalCards[card] = goal
        
        let titleLabel = UILabel()
        titleLabel.text = title
        titleLabel.font = DesignSystem.Typography.body()
        titleLabel.textColor = DesignSystem.Colors.textPrimary
        titleLabel.textAlignment = .center
        titleLabel.translatesAutoresizingMaskIntoConstraints = false
        card.addSubview(titleLabel)
        
        NSLayoutConstraint.activate([
            titleLabel.centerXAnchor.constraint(equalTo: card.centerXAnchor),
            titleLabel.centerYAnchor.constraint(equalTo: card.centerYAnchor),
            titleLabel.leadingAnchor.constraint(greaterThanOrEqualTo: card.leadingAnchor, constant: 16),
            titleLabel.trailingAnchor.constraint(lessThanOrEqualTo: card.trailingAnchor, constant: -16)
        ])
        
        return card
    }
    
    @objc private func goalSelected(_ gesture: UITapGestureRecognizer) {
        guard let card = gesture.view else { return }
        
        // Сбрасываем выделение всех карточек
        for view in stepViews[2].subviews {
            if let scrollView = view as? UIScrollView {
                for subview in scrollView.subviews {
                    if let stackView = subview as? UIStackView {
                        for cardView in stackView.arrangedSubviews {
                            cardView.layer.borderWidth = 0
                        }
                    }
                }
            }
        }
        
        // Выделяем выбранную карточку
        card.layer.borderWidth = 2
        card.layer.borderColor = DesignSystem.Colors.accentPrimary.cgColor
        
        // Определяем цель по словарю
        if let goal = goalCards[card] {
            user.goal = goal
        } else {
            // Fallback: используем индекс карточки
            let allGoals: [Goal] = [.loseWeight, .gainMass, .maintain, .health]
            if card.tag >= 0 && card.tag < allGoals.count {
                user.goal = allGoals[card.tag]
            }
        }
        
        validateCurrentStep()
    }
    
    // MARK: - Step 4: Fitness Level
    
    private func setupFitnessLevelStep(in container: UIView) {
        let stackView = UIStackView()
        stackView.axis = .vertical
        stackView.spacing = 16
        stackView.translatesAutoresizingMaskIntoConstraints = false
        container.addSubview(stackView)
        
        let hintLabel = UILabel()
        hintLabel.text = "Если давно не занимался — выбирай новичка, это нормально 😊"
        hintLabel.font = DesignSystem.Typography.caption()
        hintLabel.textColor = DesignSystem.Colors.textSecondary
        hintLabel.numberOfLines = 0
        hintLabel.textAlignment = .center
        stackView.addArrangedSubview(hintLabel)
        
        let levels: [(FitnessLevel, String)] = [
            (.beginner, "Новичок"),
            (.intermediate, "Средний уровень"),
            (.advanced, "Продвинутый")
        ]
        
        for (level, title) in levels {
            let card = createLevelCard(level: level, title: title)
            stackView.addArrangedSubview(card)
        }
        
        NSLayoutConstraint.activate([
            stackView.centerYAnchor.constraint(equalTo: container.centerYAnchor),
            stackView.leadingAnchor.constraint(equalTo: container.leadingAnchor, constant: 20),
            stackView.trailingAnchor.constraint(equalTo: container.trailingAnchor, constant: -20)
        ])
    }
    
    private func createLevelCard(level: FitnessLevel, title: String) -> UIView {
        let card = CardView()
        card.translatesAutoresizingMaskIntoConstraints = false
        card.heightAnchor.constraint(equalToConstant: 56).isActive = true
        
        let tapGesture = UITapGestureRecognizer(target: self, action: #selector(levelSelected(_:)))
        card.addGestureRecognizer(tapGesture)
        levelCards[card] = level
        
        let titleLabel = UILabel()
        titleLabel.text = title
        titleLabel.font = DesignSystem.Typography.body()
        titleLabel.textColor = DesignSystem.Colors.textPrimary
        titleLabel.textAlignment = .center
        titleLabel.translatesAutoresizingMaskIntoConstraints = false
        card.addSubview(titleLabel)
        
        NSLayoutConstraint.activate([
            titleLabel.centerXAnchor.constraint(equalTo: card.centerXAnchor),
            titleLabel.centerYAnchor.constraint(equalTo: card.centerYAnchor),
            titleLabel.leadingAnchor.constraint(greaterThanOrEqualTo: card.leadingAnchor, constant: 16),
            titleLabel.trailingAnchor.constraint(lessThanOrEqualTo: card.trailingAnchor, constant: -16)
        ])
        
        return card
    }
    
    @objc private func levelSelected(_ gesture: UITapGestureRecognizer) {
        guard let card = gesture.view else { return }
        
        // Сбрасываем выделение
        for cardView in stepViews[3].subviews {
            if let stackView = cardView as? UIStackView {
                for arrangedView in stackView.arrangedSubviews {
                    arrangedView.layer.borderWidth = 0
                }
            }
        }
        
        card.layer.borderWidth = 2
        card.layer.borderColor = DesignSystem.Colors.accentPrimary.cgColor
        
        if let level = levelCards[card] {
            user.fitnessLevel = level
        }
        
        validateCurrentStep()
    }
    
    // MARK: - Step 5: Workout Days
    
    private func setupWorkoutDaysStep(in container: UIView) {
        let stackView = UIStackView()
        stackView.axis = .vertical
        stackView.spacing = 20
        stackView.translatesAutoresizingMaskIntoConstraints = false
        container.addSubview(stackView)
        
        let hintLabel = UILabel()
        hintLabel.text = "Выбери дни для тренировок (минимум 2 дня)"
        hintLabel.font = DesignSystem.Typography.caption()
        hintLabel.textColor = DesignSystem.Colors.textSecondary
        hintLabel.textAlignment = .center
        stackView.addArrangedSubview(hintLabel)
        
        let daysStackView = UIStackView()
        daysStackView.axis = .horizontal
        daysStackView.distribution = .fillEqually
        daysStackView.spacing = 12
        daysStackView.translatesAutoresizingMaskIntoConstraints = false
        stackView.addArrangedSubview(daysStackView)
        
        let dayNames = ["Пн", "Вт", "Ср", "Чт", "Пт", "Сб", "Вс"]
        for (index, dayName) in dayNames.enumerated() {
            let button = createDayButton(day: index, title: dayName)
            daysStackView.addArrangedSubview(button)
        }
        
        NSLayoutConstraint.activate([
            stackView.centerYAnchor.constraint(equalTo: container.centerYAnchor),
            stackView.leadingAnchor.constraint(equalTo: container.leadingAnchor, constant: 20),
            stackView.trailingAnchor.constraint(equalTo: container.trailingAnchor, constant: -20)
        ])
    }
    
    private func createDayButton(day: Int, title: String) -> UIButton {
        let button = UIButton(type: .system)
        button.setTitle(title, for: .normal)
        button.titleLabel?.font = DesignSystem.Typography.body()
        button.setTitleColor(DesignSystem.Colors.textPrimary, for: .normal)
        button.backgroundColor = DesignSystem.Colors.cardBackground
        button.layer.cornerRadius = 20
        button.heightAnchor.constraint(equalToConstant: 50).isActive = true
        button.tag = day
        button.addTarget(self, action: #selector(dayToggled(_:)), for: .touchUpInside)
        return button
    }
    
    @objc private func dayToggled(_ sender: UIButton) {
        let day = sender.tag
        
        if user.workoutDays.contains(day) {
            user.workoutDays.removeAll { $0 == day }
            sender.backgroundColor = DesignSystem.Colors.cardBackground
            sender.setTitleColor(DesignSystem.Colors.textPrimary, for: .normal)
        } else {
            user.workoutDays.append(day)
            sender.backgroundColor = DesignSystem.Colors.accentPrimary
            sender.setTitleColor(DesignSystem.Colors.textPrimary, for: .normal)
        }
        
        validateCurrentStep()
    }
    
    // MARK: - Step 6: Workout Time
    
    private func setupWorkoutTimeStep(in container: UIView) {
        let stackView = UIStackView()
        stackView.axis = .vertical
        stackView.spacing = 16
        stackView.translatesAutoresizingMaskIntoConstraints = false
        container.addSubview(stackView)
        
        let times: [(WorkoutTime, String)] = [
            (.morning, "Утро (6–10)"),
            (.afternoon, "День (10–17)"),
            (.evening, "Вечер (17–22)")
        ]
        
        for (time, title) in times {
            let card = createTimeCard(time: time, title: title)
            stackView.addArrangedSubview(card)
        }
        
        NSLayoutConstraint.activate([
            stackView.centerYAnchor.constraint(equalTo: container.centerYAnchor),
            stackView.leadingAnchor.constraint(equalTo: container.leadingAnchor, constant: 20),
            stackView.trailingAnchor.constraint(equalTo: container.trailingAnchor, constant: -20)
        ])
    }
    
    private func createTimeCard(time: WorkoutTime, title: String) -> UIView {
        let card = CardView()
        card.translatesAutoresizingMaskIntoConstraints = false
        card.heightAnchor.constraint(equalToConstant: 56).isActive = true
        
        let tapGesture = UITapGestureRecognizer(target: self, action: #selector(timeSelected(_:)))
        card.addGestureRecognizer(tapGesture)
        timeCards[card] = time
        
        let titleLabel = UILabel()
        titleLabel.text = title
        titleLabel.font = DesignSystem.Typography.body()
        titleLabel.textColor = DesignSystem.Colors.textPrimary
        titleLabel.textAlignment = .center
        titleLabel.translatesAutoresizingMaskIntoConstraints = false
        card.addSubview(titleLabel)
        
        NSLayoutConstraint.activate([
            titleLabel.centerXAnchor.constraint(equalTo: card.centerXAnchor),
            titleLabel.centerYAnchor.constraint(equalTo: card.centerYAnchor),
            titleLabel.leadingAnchor.constraint(greaterThanOrEqualTo: card.leadingAnchor, constant: 16),
            titleLabel.trailingAnchor.constraint(lessThanOrEqualTo: card.trailingAnchor, constant: -16)
        ])
        
        return card
    }
    
    @objc private func timeSelected(_ gesture: UITapGestureRecognizer) {
        guard let card = gesture.view else { return }
        
        for cardView in stepViews[5].subviews {
            if let stackView = cardView as? UIStackView {
                for arrangedView in stackView.arrangedSubviews {
                    arrangedView.layer.borderWidth = 0
                }
            }
        }
        
        card.layer.borderWidth = 2
        card.layer.borderColor = DesignSystem.Colors.accentPrimary.cgColor
        
        if let time = timeCards[card] {
            user.workoutTime = time
        }
        
        validateCurrentStep()
    }
    
    // MARK: - Navigation
    
    private func validateCurrentStep() {
        var isValid = false
        
        switch currentStep {
        case 0: // Gender and Age
            isValid = user.gender != nil && user.age != nil
        case 1: // Height and Weight
            isValid = user.height != nil && user.weight != nil
        case 2: // Goal
            isValid = user.goal != nil
        case 3: // Fitness Level
            isValid = user.fitnessLevel != nil
        case 4: // Workout Days
            isValid = user.workoutDays.count >= 2 && user.workoutDays.count <= 6
        case 5: // Workout Time
            isValid = user.workoutTime != nil
        default:
            break
        }
        
        nextButton.isEnabled = isValid
    }
    
    @objc private func nextButtonTapped() {
        if currentStep < steps.count - 1 {
            currentStep += 1
            let offset = CGFloat(currentStep) * scrollView.frame.width
            scrollView.setContentOffset(CGPoint(x: offset, y: 0), animated: true)
            updateButtons()
            updateBubbleText()
            validateCurrentStep()
        } else {
            // Завершение онбординга
            finishOnboarding()
        }
    }
    
    @objc private func backButtonTapped() {
        if currentStep > 0 {
            currentStep -= 1
            let offset = CGFloat(currentStep) * scrollView.frame.width
            scrollView.setContentOffset(CGPoint(x: offset, y: 0), animated: true)
            updateButtons()
            updateBubbleText()
            validateCurrentStep()
        }
    }
    
    private func updateButtons() {
        backButton.isHidden = currentStep == 0
        
        if currentStep == steps.count - 1 {
            nextButton.setTitle("Завершить", for: .normal)
        } else {
            nextButton.setTitle("Дальше", for: .normal)
        }
    }
    
    private func finishOnboarding() {
        user.hasSeenOnboarding = true
        StorageService.shared.saveUser(user)
        
        // Инициализируем данные и создаем программу
        DataService.shared.initializeDefaultData()
        
        let exercises = StorageService.shared.loadExercises()
        let program = WorkoutProgramService.shared.generateProgram(for: user, exercises: exercises)
        StorageService.shared.saveWorkoutProgram(program)
        
        // Создаем план питания на сегодня
        createTodayMealPlan()
        
        // Переход на главный экран
        let mainTabBar = MainTabBarController()
        if let windowScene = UIApplication.shared.connectedScenes.first as? UIWindowScene,
           let window = windowScene.windows.first {
            window.rootViewController = mainTabBar
            window.makeKeyAndVisible()
        }
    }
    
    private func createTodayMealPlan() {
        let storage = StorageService.shared
        let calendar = Calendar.current
        let today = calendar.startOfDay(for: Date())
        
        // Проверяем, есть ли уже план на сегодня
        let mealPlans = storage.loadMealPlans()
        if mealPlans.contains(where: { calendar.isDate($0.date, inSameDayAs: today) }) {
            return
        }
        
        // Создаем план питания
        let dishes = storage.loadDishes()
        guard let goal = user.goal else { return }
        
        let filteredDishes = dishes.filter { $0.goal == goal }
        
        var meals: [MealPlanItem] = []
        
        // Завтрак
        if let breakfast = filteredDishes.first(where: { $0.mealType == .breakfast }) {
            meals.append(MealPlanItem(dish: breakfast, mealType: .breakfast))
        }
        
        // Обед
        if let lunch = filteredDishes.first(where: { $0.mealType == .lunch }) {
            meals.append(MealPlanItem(dish: lunch, mealType: .lunch))
        }
        
        // Ужин
        if let dinner = filteredDishes.first(where: { $0.mealType == .dinner }) {
            meals.append(MealPlanItem(dish: dinner, mealType: .dinner))
        }
        
        if !meals.isEmpty {
            let mealPlan = MealPlan(date: today, meals: meals)
            var allMealPlans = mealPlans
            allMealPlans.append(mealPlan)
            storage.saveMealPlans(allMealPlans)
        }
    }
    
    private func getBubbleText(for step: Int) -> String {
        switch step {
        case 0: return "Скажи мне немного о себе"
        case 1: return "Теперь рост и вес"
        case 2: return "Какую цель ты преследуешь?"
        case 3: return "Какой у тебя уровень подготовки?"
        case 4: return "В какие дни ты готов тренироваться?"
        case 5: return "Когда тебе удобнее заниматься?"
        default: return "Продолжаем!"
        }
    }
    
    private func updateBubbleText() {
        bubbleLabel.text = getBubbleText(for: currentStep)
    }
    
    private func createPickerToolbar(for textField: UITextField) -> UIToolbar {
        let toolbar = UIToolbar()
        toolbar.sizeToFit()
        toolbar.barTintColor = DesignSystem.Colors.cardBackground
        
        let doneButton = UIBarButtonItem(
            title: "Готово",
            style: .done,
            target: self,
            action: #selector(doneButtonTapped)
        )
        doneButton.tintColor = DesignSystem.Colors.accentPrimary
        
        let flexSpace = UIBarButtonItem(barButtonSystemItem: .flexibleSpace, target: nil, action: nil)
        
        toolbar.items = [flexSpace, doneButton]
        return toolbar
    }
    
    @objc private func doneButtonTapped() {
        view.endEditing(true)
    }
}

// MARK: - UIPickerViewDataSource & UIPickerViewDelegate

extension OnboardingDataInputViewController: UIPickerViewDataSource, UIPickerViewDelegate {
    func numberOfComponents(in pickerView: UIPickerView) -> Int {
        return 1
    }
    
    func pickerView(_ pickerView: UIPickerView, numberOfRowsInComponent component: Int) -> Int {
        if pickerView.tag == 100 { // Age picker
            return 57 // От 14 до 70 лет
        } else if pickerView.tag == 200 { // Height picker
            return 111 // От 120 до 230 см
        } else if pickerView.tag == 300 { // Weight picker
            return 341 // От 30.0 до 200.0 кг с шагом 0.5
        }
        return 0
    }
    
    func pickerView(_ pickerView: UIPickerView, titleForRow row: Int, forComponent component: Int) -> String? {
        if pickerView.tag == 100 { // Age picker
            return "\(row + 14) лет"
        } else if pickerView.tag == 200 { // Height picker
            return "\(row + 120) см"
        } else if pickerView.tag == 300 { // Weight picker
            let weight = Double(row) * 0.5 + 30.0
            return String(format: "%.1f кг", weight)
        }
        return nil
    }
    
    func pickerView(_ pickerView: UIPickerView, didSelectRow row: Int, inComponent component: Int) {
        if pickerView.tag == 100 { // Age picker
            user.age = row + 14
            // Обновляем текст в поле
            if let textField = view.viewWithTag(100) as? UITextField {
                textField.text = "\(user.age ?? 0) лет"
            }
            validateCurrentStep()
        } else if pickerView.tag == 200 { // Height picker
            user.height = row + 120
            // Обновляем текст в поле
            if let textField = view.viewWithTag(200) as? UITextField {
                textField.text = "\(user.height ?? 0) см"
            }
            validateCurrentStep()
        } else if pickerView.tag == 300 { // Weight picker
            user.weight = Double(row) * 0.5 + 30.0
            // Обновляем текст в поле
            if let textField = view.viewWithTag(300) as? UITextField {
                textField.text = String(format: "%.1f кг", user.weight ?? 0)
            }
            validateCurrentStep()
        }
    }
    
    func pickerView(_ pickerView: UIPickerView, attributedTitleForRow row: Int, forComponent component: Int) -> NSAttributedString? {
        var title: String
        if pickerView.tag == 100 { // Age picker
            title = "\(row + 14) лет"
        } else if pickerView.tag == 200 { // Height picker
            title = "\(row + 120) см"
        } else if pickerView.tag == 300 { // Weight picker
            let weight = Double(row) * 0.5 + 30.0
            title = String(format: "%.1f кг", weight)
        } else {
            return nil
        }
        
        return NSAttributedString(
            string: title,
            attributes: [
                .foregroundColor: DesignSystem.Colors.textPrimary,
                .font: DesignSystem.Typography.body()
            ]
        )
    }
}

// MARK: - UITextFieldDelegate

extension OnboardingDataInputViewController: UITextFieldDelegate {
    func textFieldDidBeginEditing(_ textField: UITextField) {
        // Устанавливаем начальное значение, если оно еще не выбрано
        if textField.tag == 100 && user.age == nil {
            // Устанавливаем среднее значение возраста
            let defaultRow = 20 // 34 года
            if let picker = textField.inputView as? UIPickerView {
                picker.selectRow(defaultRow, inComponent: 0, animated: false)
                user.age = defaultRow + 14
                textField.text = "\(user.age ?? 0) лет"
            }
        } else if textField.tag == 200 && user.height == nil {
            // Устанавливаем среднее значение роста
            let defaultRow = 55 // 175 см
            if let picker = textField.inputView as? UIPickerView {
                picker.selectRow(defaultRow, inComponent: 0, animated: false)
                user.height = defaultRow + 120
                textField.text = "\(user.height ?? 0) см"
            }
        } else if textField.tag == 300 && user.weight == nil {
            // Устанавливаем среднее значение веса
            let defaultRow = 140 // 100.0 кг
            if let picker = textField.inputView as? UIPickerView {
                picker.selectRow(defaultRow, inComponent: 0, animated: false)
                user.weight = Double(defaultRow) * 0.5 + 30.0
                textField.text = String(format: "%.1f кг", user.weight ?? 0)
            }
        }
    }
    
    func textField(_ textField: UITextField, shouldChangeCharactersIn range: NSRange, replacementString string: String) -> Bool {
        // Запрещаем ручной ввод, только пикер
        return false
    }
}

enum OnboardingStep {
    case genderAndAge
    case heightAndWeight
    case goal
    case fitnessLevel
    case workoutDays
    case workoutTime
}

// MARK: - Extensions for CaseIterable

extension Goal: CaseIterable {
    public static var allCases: [Goal] {
        return [.loseWeight, .gainMass, .maintain, .health]
    }
}

extension FitnessLevel: CaseIterable {
    public static var allCases: [FitnessLevel] {
        return [.beginner, .intermediate, .advanced]
    }
}

extension WorkoutTime: CaseIterable {
    public static var allCases: [WorkoutTime] {
        return [.morning, .afternoon, .evening]
    }
}

