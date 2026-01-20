//
//  StorageService.swift
//  fitcat
//
//  Created by Stepan Bondarenko on 23.11.2025.
//

import Foundation

class StorageService {
    static let shared = StorageService()
    
    private let userDefaults = UserDefaults.standard
    
    private enum Keys {
        static let user = "user"
        static let workouts = "workouts"
        static let exercises = "exercises"
        static let dishes = "dishes"
        static let mealPlans = "mealPlans"
        static let streak = "streak"
        static let workoutProgram = "workoutProgram"
    }
    
    // MARK: - User
    
    func saveUser(_ user: User) {
        if let encoded = try? JSONEncoder().encode(user) {
            userDefaults.set(encoded, forKey: Keys.user)
        }
    }
    
    func loadUser() -> User? {
        guard let data = userDefaults.data(forKey: Keys.user),
              let user = try? JSONDecoder().decode(User.self, from: data) else {
            return nil
        }
        return user
    }
    
    // MARK: - Workouts
    
    func saveWorkouts(_ workouts: [Workout]) {
        if let encoded = try? JSONEncoder().encode(workouts) {
            userDefaults.set(encoded, forKey: Keys.workouts)
        }
    }
    
    func loadWorkouts() -> [Workout] {
        guard let data = userDefaults.data(forKey: Keys.workouts),
              let workouts = try? JSONDecoder().decode([Workout].self, from: data) else {
            return []
        }
        return workouts
    }
    
    // MARK: - Exercises
    
    func saveExercises(_ exercises: [Exercise]) {
        if let encoded = try? JSONEncoder().encode(exercises) {
            userDefaults.set(encoded, forKey: Keys.exercises)
        }
    }
    
    func loadExercises() -> [Exercise] {
        guard let data = userDefaults.data(forKey: Keys.exercises),
              let exercises = try? JSONDecoder().decode([Exercise].self, from: data) else {
            return []
        }
        return exercises
    }
    
    // MARK: - Dishes
    
    func saveDishes(_ dishes: [Dish]) {
        if let encoded = try? JSONEncoder().encode(dishes) {
            userDefaults.set(encoded, forKey: Keys.dishes)
        }
    }
    
    func loadDishes() -> [Dish] {
        guard let data = userDefaults.data(forKey: Keys.dishes),
              let dishes = try? JSONDecoder().decode([Dish].self, from: data) else {
            return []
        }
        return dishes
    }
    
    // MARK: - Meal Plans
    
    func saveMealPlans(_ mealPlans: [MealPlan]) {
        if let encoded = try? JSONEncoder().encode(mealPlans) {
            userDefaults.set(encoded, forKey: Keys.mealPlans)
        }
    }
    
    func loadMealPlans() -> [MealPlan] {
        guard let data = userDefaults.data(forKey: Keys.mealPlans),
              let mealPlans = try? JSONDecoder().decode([MealPlan].self, from: data) else {
            return []
        }
        return mealPlans
    }
    
    // MARK: - Streak
    
    func saveStreak(_ streak: Streak) {
        if let encoded = try? JSONEncoder().encode(streak) {
            userDefaults.set(encoded, forKey: Keys.streak)
        }
    }
    
    func loadStreak() -> Streak {
        guard let data = userDefaults.data(forKey: Keys.streak),
              let streak = try? JSONDecoder().decode(Streak.self, from: data) else {
            return Streak()
        }
        return streak
    }
    
    // MARK: - Workout Program
    
    func saveWorkoutProgram(_ program: WorkoutProgram) {
        if let encoded = try? JSONEncoder().encode(program) {
            userDefaults.set(encoded, forKey: Keys.workoutProgram)
        }
    }
    
    func loadWorkoutProgram() -> WorkoutProgram? {
        guard let data = userDefaults.data(forKey: Keys.workoutProgram),
              let program = try? JSONDecoder().decode(WorkoutProgram.self, from: data) else {
            return nil
        }
        return program
    }
}

