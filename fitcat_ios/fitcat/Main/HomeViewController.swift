//
//  HomeViewController.swift
//  fitcat
//
//  Created by Stepan Bondarenko on 23.11.2025.
//

import UIKit

class HomeViewController: UIViewController {
    
    private let storage = StorageService.shared
    private var user: User?
    private var streak: Streak?
    private var todayWorkout: Workout?
    private var todayMealPlan: MealPlan?
    
    private let scrollView: UIScrollView = {
        let sv = UIScrollView()
        sv.translatesAutoresizingMaskIntoConstraints = false
        return sv
    }()
    
    private let contentView = UIView()
    private let greetingLabel = UILabel()
    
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
        title = "Главная"
        
        // Приветствие
        greetingLabel.text = "Привет, Степан! 👋"
        greetingLabel.font = DesignSystem.Typography.title1()
        greetingLabel.textColor = DesignSystem.Colors.textPrimary
        greetingLabel.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(greetingLabel)
        
        view.addSubview(scrollView)
        scrollView.addSubview(contentView)
        
        contentView.translatesAutoresizingMaskIntoConstraints = false
        
        NSLayoutConstraint.activate([
            greetingLabel.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor, constant: 20),
            greetingLabel.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 20),
            greetingLabel.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -20),
            
            scrollView.topAnchor.constraint(equalTo: greetingLabel.bottomAnchor, constant: 20),
            scrollView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            scrollView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            scrollView.bottomAnchor.constraint(equalTo: view.bottomAnchor),
            
            contentView.topAnchor.constraint(equalTo: scrollView.topAnchor),
            contentView.leadingAnchor.constraint(equalTo: scrollView.leadingAnchor),
            contentView.trailingAnchor.constraint(equalTo: scrollView.trailingAnchor),
            contentView.bottomAnchor.constraint(equalTo: scrollView.bottomAnchor),
            contentView.widthAnchor.constraint(equalTo: scrollView.widthAnchor),
            contentView.heightAnchor.constraint(greaterThanOrEqualTo: scrollView.heightAnchor)
        ])
    }
    
    private func loadData() {
        // Убеждаемся, что данные инициализированы
        DataService.shared.initializeDefaultData()
        
        user = storage.loadUser()
        streak = storage.loadStreak()
        
        // Если пользователя нет, создаем дефолтного
        if user == nil {
            user = User(name: "Пользователь")
            storage.saveUser(user!)
        }
        
        // Обновляем приветствие
        if let user = user {
            greetingLabel.text = "Привет, \(user.name)! 👋"
        }
        
        // Если программы нет, создаем её
        if storage.loadWorkoutProgram() == nil, let user = user {
            let exercises = storage.loadExercises()
            let program = WorkoutProgramService.shared.generateProgram(for: user, exercises: exercises)
            storage.saveWorkoutProgram(program)
        }
        
        // Загружаем тренировку на сегодня
        loadTodayWorkout()
        
        // Загружаем план питания на сегодня
        loadTodayMealPlan()
        
        // Если плана питания нет, создаем его
        if todayMealPlan == nil, let user = user {
            createDefaultMealPlan()
        }
        
        // Обновляем UI
        updateContent()
    }
    
    private func createDefaultMealPlan() {
        let calendar = Calendar.current
        let today = calendar.startOfDay(for: Date())
        
        let dishes = storage.loadDishes()
        guard !dishes.isEmpty else { return }
        
        // Если у пользователя нет цели, используем любые блюда
        let goal = user?.goal ?? .health
        let filteredDishes = dishes.filter { $0.goal == goal }
        let dishesToUse = filteredDishes.isEmpty ? dishes : filteredDishes
        
        var meals: [MealPlanItem] = []
        
        // Завтрак
        if let breakfast = dishesToUse.first(where: { $0.mealType == .breakfast }) {
            meals.append(MealPlanItem(dish: breakfast, mealType: .breakfast))
        } else if let anyBreakfast = dishes.first(where: { $0.mealType == .breakfast }) {
            meals.append(MealPlanItem(dish: anyBreakfast, mealType: .breakfast))
        }
        
        // Обед
        if let lunch = dishesToUse.first(where: { $0.mealType == .lunch }) {
            meals.append(MealPlanItem(dish: lunch, mealType: .lunch))
        } else if let anyLunch = dishes.first(where: { $0.mealType == .lunch }) {
            meals.append(MealPlanItem(dish: anyLunch, mealType: .lunch))
        }
        
        // Ужин
        if let dinner = dishesToUse.first(where: { $0.mealType == .dinner }) {
            meals.append(MealPlanItem(dish: dinner, mealType: .dinner))
        } else if let anyDinner = dishes.first(where: { $0.mealType == .dinner }) {
            meals.append(MealPlanItem(dish: anyDinner, mealType: .dinner))
        }
        
        if !meals.isEmpty {
            todayMealPlan = MealPlan(date: today, meals: meals)
            
            var mealPlans = storage.loadMealPlans()
            mealPlans.append(todayMealPlan!)
            storage.saveMealPlans(mealPlans)
        }
    }
    
    private func loadTodayWorkout() {
        let calendar = Calendar.current
        let today = calendar.startOfDay(for: Date())
        
        if let program = storage.loadWorkoutProgram() {
            todayWorkout = program.workoutDays.first(where: { calendar.isDate($0.date, inSameDayAs: today) })?.workout
        }
    }
    
    private func loadTodayMealPlan() {
        let calendar = Calendar.current
        let today = calendar.startOfDay(for: Date())
        
        let mealPlans = storage.loadMealPlans()
        todayMealPlan = mealPlans.first(where: { calendar.isDate($0.date, inSameDayAs: today) })
    }
    
    private func updateContent() {
        contentView.subviews.forEach { $0.removeFromSuperview() }
        
        let stackView = UIStackView()
        stackView.axis = .vertical
        stackView.spacing = 16
        stackView.translatesAutoresizingMaskIntoConstraints = false
        contentView.addSubview(stackView)
        
        // Рекорд карточка
        let recordCard = createRecordCard()
        stackView.addArrangedSubview(recordCard)
        
        // Совет от котика
        let tipCard = createTipCard()
        stackView.addArrangedSubview(tipCard)
        
        // Тренировка на сегодня
        if let workout = todayWorkout {
            let workoutCard = createWorkoutCard(workout: workout)
            stackView.addArrangedSubview(workoutCard)
        } else {
            let restCard = createRestDayCard()
            stackView.addArrangedSubview(restCard)
        }
        
        // Завтрак карточка
        let breakfastCard = createBreakfastCard()
        stackView.addArrangedSubview(breakfastCard)
        
        NSLayoutConstraint.activate([
            stackView.topAnchor.constraint(equalTo: contentView.topAnchor, constant: 20),
            stackView.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 20),
            stackView.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -20),
            stackView.bottomAnchor.constraint(equalTo: contentView.bottomAnchor, constant: -20)
        ])
        
        // Обновляем layout для правильного расчета высоты
        view.layoutIfNeeded()
    }
    
    private func createRecordCard() -> UIView {
        let card = CardView()
        card.translatesAutoresizingMaskIntoConstraints = false
        
        let stackView = UIStackView()
        stackView.axis = .horizontal
        stackView.spacing = 12
        stackView.alignment = .center
        stackView.translatesAutoresizingMaskIntoConstraints = false
        card.addSubview(stackView)
        
        let iconLabel = UILabel()
        iconLabel.text = "🔥"
        iconLabel.font = UIFont.systemFont(ofSize: 24)
        stackView.addArrangedSubview(iconLabel)
        
        let recordLabel = UILabel()
        recordLabel.text = "Рекорд: \(streak?.currentDays ?? 0) дней"
        recordLabel.font = DesignSystem.Typography.body()
        recordLabel.textColor = DesignSystem.Colors.textPrimary
        stackView.addArrangedSubview(recordLabel)
        
        NSLayoutConstraint.activate([
            stackView.topAnchor.constraint(equalTo: card.topAnchor, constant: 16),
            stackView.leadingAnchor.constraint(equalTo: card.leadingAnchor, constant: 20),
            stackView.trailingAnchor.constraint(equalTo: card.trailingAnchor, constant: -20),
            stackView.bottomAnchor.constraint(equalTo: card.bottomAnchor, constant: -16)
        ])
        
        return card
    }
    
    private func createTipCard() -> UIView {
        let card = CardView()
        card.translatesAutoresizingMaskIntoConstraints = false
        
        let stackView = UIStackView()
        stackView.axis = .vertical
        stackView.spacing = 8
        stackView.translatesAutoresizingMaskIntoConstraints = false
        card.addSubview(stackView)
        
        let headerStackView = UIStackView()
        headerStackView.axis = .horizontal
        headerStackView.spacing = 12
        headerStackView.alignment = .center
        stackView.addArrangedSubview(headerStackView)
        
        let iconLabel = UILabel()
        iconLabel.text = "💡"
        iconLabel.font = UIFont.systemFont(ofSize: 24)
        headerStackView.addArrangedSubview(iconLabel)
        
        let titleLabel = UILabel()
        titleLabel.text = "Совет от Фитика"
        titleLabel.font = DesignSystem.Typography.body()
        titleLabel.textColor = DesignSystem.Colors.textPrimary
        headerStackView.addArrangedSubview(titleLabel)
        
        let tipLabel = UILabel()
        tipLabel.text = getRandomTip()
        tipLabel.font = DesignSystem.Typography.body()
        tipLabel.textColor = DesignSystem.Colors.textSecondary
        tipLabel.numberOfLines = 0
        stackView.addArrangedSubview(tipLabel)
        
        NSLayoutConstraint.activate([
            stackView.topAnchor.constraint(equalTo: card.topAnchor, constant: 16),
            stackView.leadingAnchor.constraint(equalTo: card.leadingAnchor, constant: 20),
            stackView.trailingAnchor.constraint(equalTo: card.trailingAnchor, constant: -20),
            stackView.bottomAnchor.constraint(equalTo: card.bottomAnchor, constant: -16)
        ])
        
        return card
    }
    
    private func getRandomTip() -> String {
        let tips = [
            "Помни про восстановление - это тоже часть прогресса! 😴",
            "Не пропускай разминку перед тренировкой! 🏃",
            "Пей достаточно воды в течение дня! 💧",
            "Каждый день - это новый шанс стать лучше! 💪",
            "Отдых так же важен, как и тренировки! 🛌"
        ]
        return tips.randomElement() ?? tips[0]
    }
    
    private func createWorkoutCard(workout: Workout) -> UIView {
        let card = CardView()
        card.translatesAutoresizingMaskIntoConstraints = false
        
        let stackView = UIStackView()
        stackView.axis = .vertical
        stackView.spacing = 12
        stackView.translatesAutoresizingMaskIntoConstraints = false
        card.addSubview(stackView)
        
        let headerStackView = UIStackView()
        headerStackView.axis = .horizontal
        headerStackView.spacing = 12
        headerStackView.alignment = .center
        stackView.addArrangedSubview(headerStackView)
        
        let iconLabel = UILabel()
        iconLabel.text = "🏋️‍♂️"
        iconLabel.font = UIFont.systemFont(ofSize: 24)
        headerStackView.addArrangedSubview(iconLabel)
        
        let titleLabel = UILabel()
        titleLabel.text = "Тренировка на сегодня"
        titleLabel.font = DesignSystem.Typography.body()
        titleLabel.textColor = DesignSystem.Colors.textPrimary
        headerStackView.addArrangedSubview(titleLabel)
        
        let workoutNameLabel = UILabel()
        workoutNameLabel.text = workout.name
        workoutNameLabel.font = DesignSystem.Typography.title2()
        workoutNameLabel.textColor = DesignSystem.Colors.textPrimary
        stackView.addArrangedSubview(workoutNameLabel)
        
        let timeStackView = UIStackView()
        timeStackView.axis = .horizontal
        timeStackView.spacing = 8
        timeStackView.alignment = .center
        stackView.addArrangedSubview(timeStackView)
        
        let clockIcon = UILabel()
        clockIcon.text = "⏰"
        clockIcon.font = UIFont.systemFont(ofSize: 16)
        timeStackView.addArrangedSubview(clockIcon)
        
        let timeLabel = UILabel()
        timeLabel.text = "\(workout.estimatedDuration) минут"
        timeLabel.font = DesignSystem.Typography.body()
        timeLabel.textColor = DesignSystem.Colors.textSecondary
        timeStackView.addArrangedSubview(timeLabel)
        
        let exercisesLabel = UILabel()
        exercisesLabel.text = "Упражнения:"
        exercisesLabel.font = DesignSystem.Typography.body()
        exercisesLabel.textColor = DesignSystem.Colors.textPrimary
        stackView.addArrangedSubview(exercisesLabel)
        
        let exercisesListLabel = UILabel()
        let exercises = getWorkoutExercisesNames(workout: workout)
        exercisesListLabel.text = exercises
        exercisesListLabel.font = DesignSystem.Typography.body()
        exercisesListLabel.textColor = DesignSystem.Colors.textSecondary
        exercisesListLabel.numberOfLines = 0
        stackView.addArrangedSubview(exercisesListLabel)
        
        NSLayoutConstraint.activate([
            stackView.topAnchor.constraint(equalTo: card.topAnchor, constant: 16),
            stackView.leadingAnchor.constraint(equalTo: card.leadingAnchor, constant: 20),
            stackView.trailingAnchor.constraint(equalTo: card.trailingAnchor, constant: -20),
            stackView.bottomAnchor.constraint(equalTo: card.bottomAnchor, constant: -16)
        ])
        
        return card
    }
    
    private func getWorkoutExercisesNames(workout: Workout) -> String {
        let allExercises = storage.loadExercises()
        let exerciseNames = workout.exercises.compactMap { workoutExercise in
            allExercises.first(where: { $0.id == workoutExercise.exerciseId })?.name
        }
        return exerciseNames.joined(separator: " • ")
    }
    
    private func createRestDayCard() -> UIView {
        let card = CardView()
        card.translatesAutoresizingMaskIntoConstraints = false
        
        let label = UILabel()
        label.text = "Сегодня у тебя день восстановления. Прогуляйся, выпей воды 😺"
        label.font = DesignSystem.Typography.body()
        label.textColor = DesignSystem.Colors.textSecondary
        label.numberOfLines = 0
        label.textAlignment = .center
        label.translatesAutoresizingMaskIntoConstraints = false
        card.addSubview(label)
        
        NSLayoutConstraint.activate([
            label.topAnchor.constraint(equalTo: card.topAnchor, constant: 20),
            label.leadingAnchor.constraint(equalTo: card.leadingAnchor, constant: 20),
            label.trailingAnchor.constraint(equalTo: card.trailingAnchor, constant: -20),
            label.bottomAnchor.constraint(equalTo: card.bottomAnchor, constant: -20)
        ])
        
        return card
    }
    
    private func createBreakfastCard() -> UIView {
        let card = CardView()
        card.translatesAutoresizingMaskIntoConstraints = false
        
        let stackView = UIStackView()
        stackView.axis = .vertical
        stackView.spacing = 8
        stackView.translatesAutoresizingMaskIntoConstraints = false
        card.addSubview(stackView)
        
        let headerStackView = UIStackView()
        headerStackView.axis = .horizontal
        headerStackView.spacing = 12
        headerStackView.alignment = .center
        stackView.addArrangedSubview(headerStackView)
        
        let iconLabel = UILabel()
        iconLabel.text = "🍴"
        iconLabel.font = UIFont.systemFont(ofSize: 24)
        headerStackView.addArrangedSubview(iconLabel)
        
        let titleLabel = UILabel()
        titleLabel.text = "Завтрак"
        titleLabel.font = DesignSystem.Typography.title2()
        titleLabel.textColor = DesignSystem.Colors.textPrimary
        headerStackView.addArrangedSubview(titleLabel)
        
        let mealInfoLabel = UILabel()
        if let mealPlan = todayMealPlan,
           let breakfast = mealPlan.meals.first(where: { $0.mealType == .breakfast }) {
            mealInfoLabel.text = "\(breakfast.dish.name) • \(breakfast.dish.calories) ккал"
        } else {
            mealInfoLabel.text = "План питания не настроен"
        }
        mealInfoLabel.font = DesignSystem.Typography.body()
        mealInfoLabel.textColor = DesignSystem.Colors.textSecondary
        stackView.addArrangedSubview(mealInfoLabel)
        
        NSLayoutConstraint.activate([
            stackView.topAnchor.constraint(equalTo: card.topAnchor, constant: 16),
            stackView.leadingAnchor.constraint(equalTo: card.leadingAnchor, constant: 20),
            stackView.trailingAnchor.constraint(equalTo: card.trailingAnchor, constant: -20),
            stackView.bottomAnchor.constraint(equalTo: card.bottomAnchor, constant: -16)
        ])
        
        return card
    }
}
