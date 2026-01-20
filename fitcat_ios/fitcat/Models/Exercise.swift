//
//  Exercise.swift
//  fitcat
//
//  Created by Stepan Bondarenko on 23.11.2025.
//

import Foundation

enum MuscleGroup: String, Codable {
    case legs = "legs"
    case glutes = "glutes"
    case back = "back"
    case chest = "chest"
    case shoulders = "shoulders"
    case abs = "abs"
    case fullBody = "fullBody"
    
    var displayName: String {
        switch self {
        case .legs: return "Ноги"
        case .glutes: return "Ягодицы"
        case .back: return "Спина"
        case .chest: return "Грудь"
        case .shoulders: return "Плечи"
        case .abs: return "Пресс"
        case .fullBody: return "Всё тело"
        }
    }
}

enum Equipment: String, Codable {
    case none = "none"
    case home = "home"
    case gym = "gym"
    
    var displayName: String {
        switch self {
        case .none: return "Без оборудования"
        case .home: return "Дом"
        case .gym: return "Зал"
        }
    }
}

struct Exercise: Codable, Identifiable {
    var id: String
    var name: String
    var description: String
    var muscleGroup: MuscleGroup
    var level: FitnessLevel
    var goal: Goal
    var equipment: Equipment
    var technique: [String] // Пошаговая техника
    var recommendations: String
    var imageURL: String?
    var videoURL: String?
    var defaultSets: Int
    var defaultReps: Int?
    var defaultDuration: Int? // секунды
    
    init(id: String = UUID().uuidString, name: String, description: String, muscleGroup: MuscleGroup, level: FitnessLevel, goal: Goal, equipment: Equipment = .none, technique: [String] = [], recommendations: String = "", defaultSets: Int = 3, defaultReps: Int? = nil, defaultDuration: Int? = nil) {
        self.id = id
        self.name = name
        self.description = description
        self.muscleGroup = muscleGroup
        self.level = level
        self.goal = goal
        self.equipment = equipment
        self.technique = technique
        self.recommendations = recommendations
        self.defaultSets = defaultSets
        self.defaultReps = defaultReps
        self.defaultDuration = defaultDuration
    }
}

