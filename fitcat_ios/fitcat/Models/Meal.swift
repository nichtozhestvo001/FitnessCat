//
//  Meal.swift
//  fitcat
//
//  Created by Stepan Bondarenko on 23.11.2025.
//

import Foundation

enum MealType: String, Codable {
    case breakfast = "breakfast"
    case lunch = "lunch"
    case dinner = "dinner"
    case snack = "snack"
    
    var displayName: String {
        switch self {
        case .breakfast: return "Завтрак"
        case .lunch: return "Обед"
        case .dinner: return "Ужин"
        case .snack: return "Перекус"
        }
    }
}

struct Dish: Codable, Identifiable {
    var id: String
    var name: String
    var calories: Int
    var protein: Double // граммы
    var fat: Double
    var carbs: Double
    var portion: Int // граммы
    var ingredients: [String]
    var steps: [String] // Этапы приготовления
    var goal: Goal
    var mealType: MealType
    var imageURL: String?
    
    init(id: String = UUID().uuidString, name: String, calories: Int, protein: Double, fat: Double, carbs: Double, portion: Int = 100, ingredients: [String] = [], steps: [String] = [], goal: Goal = .health, mealType: MealType = .breakfast, imageURL: String? = nil) {
        self.id = id
        self.name = name
        self.calories = calories
        self.protein = protein
        self.fat = fat
        self.carbs = carbs
        self.portion = portion
        self.ingredients = ingredients
        self.steps = steps
        self.goal = goal
        self.mealType = mealType
        self.imageURL = imageURL
    }
}

struct MealPlan: Codable {
    var date: Date
    var meals: [MealPlanItem]
    var totalCalories: Int
    
    init(date: Date, meals: [MealPlanItem] = []) {
        self.date = date
        self.meals = meals
        self.totalCalories = meals.reduce(0) { $0 + $1.dish.calories }
    }
}

struct MealPlanItem: Codable, Identifiable {
    var id: String
    var dish: Dish
    var mealType: MealType
    var isCompleted: Bool
    
    init(id: String = UUID().uuidString, dish: Dish, mealType: MealType) {
        self.id = id
        self.dish = dish
        self.mealType = mealType
        self.isCompleted = false
    }
}

