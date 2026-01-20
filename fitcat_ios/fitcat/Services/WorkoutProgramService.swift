//
//  WorkoutProgramService.swift
//  fitcat
//
//  Created by Stepan Bondarenko on 23.11.2025.
//

import Foundation

class WorkoutProgramService {
    static let shared = WorkoutProgramService()
    
    private init() {}
    
    func generateProgram(for user: User, exercises: [Exercise]) -> WorkoutProgram {
        var program = WorkoutProgram(goal: user.goal ?? .health, fitnessLevel: user.fitnessLevel ?? .beginner)
        
        let calendar = Calendar.current
        let today = calendar.startOfDay(for: Date())
        
        // Генерируем программу на 4 недели вперед
        for weekOffset in 0..<4 {
            for dayOffset in 0..<7 {
                guard let date = calendar.date(byAdding: .day, value: weekOffset * 7 + dayOffset, to: today) else { continue }
                
                let weekday = calendar.component(.weekday, from: date)
                let workoutDayIndex = (weekday + 5) % 7 // Конвертируем в 0-6 (Пн-Вс)
                
                if user.workoutDays.contains(workoutDayIndex) {
                    // Тренировочный день
                    let workout = generateWorkout(for: user, exercises: exercises, date: date, weekOffset: weekOffset)
                    program.workoutDays.append(WorkoutDay(date: date, workout: workout, isRestDay: false))
                } else {
                    // День отдыха
                    program.workoutDays.append(WorkoutDay(date: date, isRestDay: true))
                }
            }
        }
        
        return program
    }
    
    private func generateWorkout(for user: User, exercises: [Exercise], date: Date, weekOffset: Int) -> Workout {
        let goal = user.goal ?? .health
        let level = user.fitnessLevel ?? .beginner
        
        let filteredExercises = exercises.filter { exercise in
            exercise.goal == goal && exercise.level == level
        }
        
        var workoutExercises: [WorkoutExercise] = []
        var workoutName = ""
        
        switch goal {
        case .loseWeight:
            // Похудение: кардио + базовые силовые
            if weekOffset % 2 == 0 {
                workoutName = "Всё тело + Кардио"
                let fullBody = filteredExercises.filter { $0.muscleGroup == .fullBody }
                workoutExercises = Array(fullBody.prefix(4)).map { exercise in
                    WorkoutExercise(exerciseId: exercise.id, sets: 3, reps: 15)
                }
            } else {
                workoutName = "Кардио"
                let cardio = filteredExercises.filter { $0.muscleGroup == .fullBody }
                workoutExercises = Array(cardio.prefix(3)).map { exercise in
                    WorkoutExercise(exerciseId: exercise.id, sets: 2, reps: 20)
                }
            }
            
        case .gainMass:
            // Набор массы: сплит по группам
            let calendar = Calendar.current
            let weekday = calendar.component(.weekday, from: date)
            let dayIndex = (weekday + 5) % 7
            
            switch dayIndex % 3 {
            case 0:
                workoutName = "Ноги и Ягодицы"
                let legs = filteredExercises.filter { $0.muscleGroup == .legs || $0.muscleGroup == .glutes }
                workoutExercises = Array(legs.prefix(5)).map { exercise in
                    WorkoutExercise(exerciseId: exercise.id, sets: level == .beginner ? 3 : 4, reps: level == .beginner ? 12 : 10)
                }
            case 1:
                workoutName = "Спина и Грудь"
                let upper = filteredExercises.filter { $0.muscleGroup == .back || $0.muscleGroup == .chest }
                workoutExercises = Array(upper.prefix(5)).map { exercise in
                    WorkoutExercise(exerciseId: exercise.id, sets: level == .beginner ? 3 : 4, reps: level == .beginner ? 12 : 10)
                }
            default:
                workoutName = "Плечи и Пресс"
                let shoulders = filteredExercises.filter { $0.muscleGroup == .shoulders || $0.muscleGroup == .abs }
                workoutExercises = Array(shoulders.prefix(4)).map { exercise in
                    WorkoutExercise(exerciseId: exercise.id, sets: level == .beginner ? 3 : 4, reps: level == .beginner ? 12 : 10)
                }
            }
            
        case .maintain, .health:
            // Поддержание/Здоровье: чередование
            workoutName = "Всё тело"
            let fullBody = filteredExercises.filter { $0.muscleGroup == .fullBody }
            workoutExercises = Array(fullBody.prefix(6)).map { exercise in
                WorkoutExercise(exerciseId: exercise.id, sets: 2, reps: 15)
            }
        }
        
        // Если упражнений не хватило, добавляем любые подходящие
        if workoutExercises.isEmpty {
            workoutExercises = Array(filteredExercises.prefix(5)).map { exercise in
                WorkoutExercise(exerciseId: exercise.id, sets: 3, reps: 12)
            }
            workoutName = "Тренировка"
        }
        
        let estimatedDuration = workoutExercises.count * 8 // ~8 минут на упражнение
        
        return Workout(name: workoutName, date: date, exercises: workoutExercises, estimatedDuration: estimatedDuration)
    }
}

