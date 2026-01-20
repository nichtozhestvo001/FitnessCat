//
//  User.swift
//  fitcat
//
//  Created by Stepan Bondarenko on 23.11.2025.
//

import Foundation

enum Gender: String, Codable {
    case male = "male"
    case female = "female"
    case other = "other"
}

enum Goal: String, Codable {
    case loseWeight = "loseWeight"
    case gainMass = "gainMass"
    case maintain = "maintain"
    case health = "health"
    
    var displayName: String {
        switch self {
        case .loseWeight: return "Похудеть"
        case .gainMass: return "Набрать массу"
        case .maintain: return "Поддерживать форму"
        case .health: return "Здоровье и активность"
        }
    }
}

enum FitnessLevel: String, Codable {
    case beginner = "beginner"
    case intermediate = "intermediate"
    case advanced = "advanced"
    
    var displayName: String {
        switch self {
        case .beginner: return "Новичок"
        case .intermediate: return "Средний уровень"
        case .advanced: return "Продвинутый"
        }
    }
}

enum WorkoutTime: String, Codable {
    case morning = "morning"
    case afternoon = "afternoon"
    case evening = "evening"
    
    var displayName: String {
        switch self {
        case .morning: return "Утро (6–10)"
        case .afternoon: return "День (10–17)"
        case .evening: return "Вечер (17–22)"
        }
    }
}

struct User: Codable {
    var id: String
    var name: String
    var gender: Gender?
    var age: Int?
    var height: Int? // см
    var weight: Double? // кг
    var goal: Goal?
    var fitnessLevel: FitnessLevel?
    var workoutDays: [Int] = [] // 0 = Понедельник, 6 = Воскресенье
    var workoutTime: WorkoutTime?
    var registrationDate: Date
    var hasSeenOnboarding: Bool
    
    init(id: String = UUID().uuidString, name: String = "Пользователь") {
        self.id = id
        self.name = name
        self.registrationDate = Date()
        self.hasSeenOnboarding = false
    }
}

