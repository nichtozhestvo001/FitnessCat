//
//  Workout.swift
//  fitcat
//
//  Created by Stepan Bondarenko on 23.11.2025.
//

import Foundation

enum WorkoutStatus: String, Codable {
    case planned = "planned"
    case inProgress = "inProgress"
    case completed = "completed"
    case skipped = "skipped"
}

struct Workout: Codable, Identifiable {
    var id: String
    var name: String
    var date: Date
    var exercises: [WorkoutExercise]
    var estimatedDuration: Int // минуты
    var status: WorkoutStatus
    var completedAt: Date?
    
    init(id: String = UUID().uuidString, name: String, date: Date, exercises: [WorkoutExercise] = [], estimatedDuration: Int = 45) {
        self.id = id
        self.name = name
        self.date = date
        self.exercises = exercises
        self.estimatedDuration = estimatedDuration
        self.status = .planned
    }
}

struct WorkoutExercise: Codable, Identifiable {
    var id: String
    var exerciseId: String
    var sets: Int
    var reps: Int?
    var duration: Int? // секунды для статических упражнений
    var completed: Bool
    
    init(id: String = UUID().uuidString, exerciseId: String, sets: Int, reps: Int? = nil, duration: Int? = nil) {
        self.id = id
        self.exerciseId = exerciseId
        self.sets = sets
        self.reps = reps
        self.duration = duration
        self.completed = false
    }
}

struct WorkoutProgram: Codable {
    var id: String
    var goal: Goal
    var fitnessLevel: FitnessLevel
    var workoutDays: [WorkoutDay]
    
    init(id: String = UUID().uuidString, goal: Goal, fitnessLevel: FitnessLevel) {
        self.id = id
        self.goal = goal
        self.fitnessLevel = fitnessLevel
        self.workoutDays = []
    }
}

struct WorkoutDay: Codable, Identifiable {
    var id: String
    var date: Date
    var workout: Workout?
    var isRestDay: Bool
    
    init(id: String = UUID().uuidString, date: Date, workout: Workout? = nil, isRestDay: Bool = false) {
        self.id = id
        self.date = date
        self.workout = workout
        self.isRestDay = isRestDay
    }
}

struct Streak: Codable {
    var currentDays: Int
    var lastWorkoutDate: Date?
    
    init() {
        self.currentDays = 0
        self.lastWorkoutDate = nil
    }
}

