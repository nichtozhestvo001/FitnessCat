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
    
    private func setupUI() {
        view.backgroundColor = DesignSystem.Colors.backgroundMain
        
        // Градиентная верхняя часть
        let gradientView = GradientView()
        gradientView.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(gradientView)
        
        // Котик с баблом
        let catLabel = UILabel()
        catLabel.text = "🐱"
        catLabel.font = UIFont.systemFont(ofSize: 60)
        catLabel.textAlignment = .center
        catLabel.translatesAutoresizingMaskIntoConstraints = false
        gradientView.addSubview(catLabel)
        
        let bubbleLabel = UILabel()
        bubbleLabel.text = getBubbleText(for: currentStep)
        bubbleLabel.font = DesignSystem.Typography.body()
        bubbleLabel.textColor = DesignSystem.Colors.textPrimary
        bubbleLabel.textAlignment = .center
        bubbleLabel.numberOfLines = 0
        bubbleLabel.translatesAutoresizingMaskIntoConstraints = false
        gradientView.addSubview(bubbleLabel)
        
        view.addSubview(scrollView)
        scrollView.addSubview(contentView)
        view.addSubview(nextButton)
        view.addSubview(backButton)
        
        nextButton.addTarget(self, action: #selector(nextButtonTapped), for: .touchUpInside)
        backButton.addTarget(self, action: #selector(backButtonTapped), for: .touchUpInside)
        
        NSLayoutConstraint.activate([
            gradientView.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor),
            gradientView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            gradientView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            gradientView.heightAnchor.constraint(equalTo: view.heightAnchor, multiplier: 0.33),
            
            catLabel.centerXAnchor.constraint(equalTo: gradientView.centerXAnchor),
            catLabel.centerYAnchor.constraint(equalTo: gradientView.centerYAnchor, constant: -20),
            
            bubbleLabel.topAnchor.constraint(equalTo: catLabel.bottomAnchor, constant: 20),
            bubbleLabel.leadingAnchor.constraint(equalTo: gradientView.leadingAnchor, constant: 30),
            bubbleLabel.trailingAnchor.constraint(equalTo: gradientView.trailingAnchor, constant: -30),
            
            scrollView.topAnchor.constraint(equalTo: gradientView.bottomAnchor),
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
        
        let ageTextField = UITextField()
        ageTextField.placeholder = "Введите возраст"
        ageTextField.keyboardType = .numberPad
        ageTextField.textColor = DesignSystem.Colors.textPrimary
        ageTextField.backgroundColor = DesignSystem.Colors.cardBackground
        ageTextField.layer.cornerRadius = 12
        ageTextField.leftView = UIView(frame: CGRect(x: 0, y: 0, width: 16, height: 0))
        ageTextField.leftViewMode = .always
        ageTextField.addTarget(self, action: #selector(ageChanged(_:)), for: .editingChanged)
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
    
    @objc private func ageChanged(_ sender: UITextField) {
        if let text = sender.text, let age = Int(text), age >= 14 && age <= 70 {
            user.age = age
        } else {
            user.age = nil
        }
        validateCurrentStep()
    }
    
    // MARK: - Step 2: Height and Weight
    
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
        
        let heightTextField = UITextField()
        heightTextField.placeholder = "Введите рост"
        heightTextField.keyboardType = .numberPad
        heightTextField.textColor = DesignSystem.Colors.textPrimary
        heightTextField.backgroundColor = DesignSystem.Colors.cardBackground
        heightTextField.layer.cornerRadius = 12
        heightTextField.leftView = UIView(frame: CGRect(x: 0, y: 0, width: 16, height: 0))
        heightTextField.leftViewMode = .always
        heightTextField.addTarget(self, action: #selector(heightChanged(_:)), for: .editingChanged)
        heightTextField.heightAnchor.constraint(equalToConstant: 50).isActive = true
        stackView.addArrangedSubview(heightTextField)
        
        // Weight
        let weightLabel = UILabel()
        weightLabel.text = "Вес (кг)"
        weightLabel.font = DesignSystem.Typography.title2()
        weightLabel.textColor = DesignSystem.Colors.textPrimary
        stackView.addArrangedSubview(weightLabel)
        
        let weightTextField = UITextField()
        weightTextField.placeholder = "Введите вес"
        weightTextField.keyboardType = .decimalPad
        weightTextField.textColor = DesignSystem.Colors.textPrimary
        weightTextField.backgroundColor = DesignSystem.Colors.cardBackground
        weightTextField.layer.cornerRadius = 12
        weightTextField.leftView = UIView(frame: CGRect(x: 0, y: 0, width: 16, height: 0))
        weightTextField.leftViewMode = .always
        weightTextField.addTarget(self, action: #selector(weightChanged(_:)), for: .editingChanged)
        weightTextField.heightAnchor.constraint(equalToConstant: 50).isActive = true
        stackView.addArrangedSubview(weightTextField)
        
        NSLayoutConstraint.activate([
            stackView.centerYAnchor.constraint(equalTo: container.centerYAnchor),
            stackView.leadingAnchor.constraint(equalTo: container.leadingAnchor, constant: 30),
            stackView.trailingAnchor.constraint(equalTo: container.trailingAnchor, constant: -30)
        ])
    }
    
    @objc private func heightChanged(_ sender: UITextField) {
        if let text = sender.text, let height = Int(text), height >= 120 && height <= 230 {
            user.height = height
        } else {
            user.height = nil
        }
        validateCurrentStep()
    }
    
    @objc private func weightChanged(_ sender: UITextField) {
        if let text = sender.text, let weight = Double(text), weight >= 30 && weight <= 200 {
            user.weight = weight
        } else {
            user.weight = nil
        }
        validateCurrentStep()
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
        
        let goals: [(Goal, String, String)] = [
            (.loseWeight, "Похудеть", "↘️"),
            (.gainMass, "Набрать массу", "💪"),
            (.maintain, "Поддерживать форму", "⚖️"),
            (.health, "Здоровье и активность", "❤️")
        ]
        
        for (goal, title, emoji) in goals {
            let card = createGoalCard(goal: goal, title: title, emoji: emoji)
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
    
    private func createGoalCard(goal: Goal, title: String, emoji: String) -> UIView {
        let card = CardView()
        card.translatesAutoresizingMaskIntoConstraints = false
        card.heightAnchor.constraint(equalToConstant: 80).isActive = true
        
        let tapGesture = UITapGestureRecognizer(target: self, action: #selector(goalSelected(_:)))
        card.addGestureRecognizer(tapGesture)
        card.tag = goal.hashValue
        
        let stackView = UIStackView()
        stackView.axis = .horizontal
        stackView.spacing = 16
        stackView.alignment = .center
        stackView.translatesAutoresizingMaskIntoConstraints = false
        card.addSubview(stackView)
        
        let emojiLabel = UILabel()
        emojiLabel.text = emoji
        emojiLabel.font = UIFont.systemFont(ofSize: 40)
        stackView.addArrangedSubview(emojiLabel)
        
        let titleLabel = UILabel()
        titleLabel.text = title
        titleLabel.font = DesignSystem.Typography.title2()
        titleLabel.textColor = DesignSystem.Colors.textPrimary
        stackView.addArrangedSubview(titleLabel)
        
        NSLayoutConstraint.activate([
            stackView.topAnchor.constraint(equalTo: card.topAnchor, constant: 16),
            stackView.leadingAnchor.constraint(equalTo: card.leadingAnchor, constant: 20),
            stackView.trailingAnchor.constraint(equalTo: card.trailingAnchor, constant: -20),
            stackView.bottomAnchor.constraint(equalTo: card.bottomAnchor, constant: -16)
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
        card.heightAnchor.constraint(equalToConstant: 70).isActive = true
        
        let tapGesture = UITapGestureRecognizer(target: self, action: #selector(levelSelected(_:)))
        card.addGestureRecognizer(tapGesture)
        levelCards[card] = level
        
        let titleLabel = UILabel()
        titleLabel.text = title
        titleLabel.font = DesignSystem.Typography.title2()
        titleLabel.textColor = DesignSystem.Colors.textPrimary
        titleLabel.textAlignment = .center
        titleLabel.translatesAutoresizingMaskIntoConstraints = false
        card.addSubview(titleLabel)
        
        NSLayoutConstraint.activate([
            titleLabel.centerXAnchor.constraint(equalTo: card.centerXAnchor),
            titleLabel.centerYAnchor.constraint(equalTo: card.centerYAnchor)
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
        card.heightAnchor.constraint(equalToConstant: 70).isActive = true
        
        let tapGesture = UITapGestureRecognizer(target: self, action: #selector(timeSelected(_:)))
        card.addGestureRecognizer(tapGesture)
        timeCards[card] = time
        
        let titleLabel = UILabel()
        titleLabel.text = title
        titleLabel.font = DesignSystem.Typography.title2()
        titleLabel.textColor = DesignSystem.Colors.textPrimary
        titleLabel.textAlignment = .center
        titleLabel.translatesAutoresizingMaskIntoConstraints = false
        card.addSubview(titleLabel)
        
        NSLayoutConstraint.activate([
            titleLabel.centerXAnchor.constraint(equalTo: card.centerXAnchor),
            titleLabel.centerYAnchor.constraint(equalTo: card.centerYAnchor)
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
        
        // Переход на главный экран
        let mainTabBar = MainTabBarController()
        if let windowScene = UIApplication.shared.connectedScenes.first as? UIWindowScene,
           let window = windowScene.windows.first {
            window.rootViewController = mainTabBar
            window.makeKeyAndVisible()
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

