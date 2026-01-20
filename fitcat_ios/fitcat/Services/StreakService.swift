//
//  StreakService.swift
//  fitcat
//
//  Created by Stepan Bondarenko on 23.11.2025.
//

import Foundation

class StreakService {
    static let shared = StreakService()
    
    private let storage = StorageService.shared
    
    func updateStreak(for user: User, workoutDate: Date) {
        var streak = storage.loadStreak()
        let calendar = Calendar.current
        let today = calendar.startOfDay(for: Date())
        let workoutDay = calendar.startOfDay(for: workoutDate)
        
        if let lastDate = streak.lastWorkoutDate {
            let lastDay = calendar.startOfDay(for: lastDate)
            let daysDifference = calendar.dateComponents([.day], from: lastDay, to: workoutDay).day ?? 0
            
            if daysDifference == 1 {
                // Продолжение стрика
                streak.currentDays += 1
            } else if daysDifference == 0 {
                // Тренировка в тот же день - не увеличиваем стрик
                return
            } else {
                // Пропуск дней - сброс стрика
                streak.currentDays = 1
            }
        } else {
            // Первая тренировка
            streak.currentDays = 1
        }
        
        streak.lastWorkoutDate = workoutDay
        storage.saveStreak(streak)
    }
    
    func checkStreakReset(for user: User) {
        var streak = storage.loadStreak()
        guard let lastDate = streak.lastWorkoutDate else { return }
        
        let calendar = Calendar.current
        let today = calendar.startOfDay(for: Date())
        let lastDay = calendar.startOfDay(for: lastDate)
        
        let daysDifference = calendar.dateComponents([.day], from: lastDay, to: today).day ?? 0
        
        // Проверяем, был ли пропущен тренировочный день
        if daysDifference > 1 {
            // Проверяем все дни между последней тренировкой и сегодня
            for dayOffset in 1..<daysDifference {
                guard let checkDate = calendar.date(byAdding: .day, value: dayOffset, to: lastDay) else { continue }
                let weekday = calendar.component(.weekday, from: checkDate)
                let workoutDayIndex = (weekday + 5) % 7
                
                if user.workoutDays.contains(workoutDayIndex) {
                    // Пропущен тренировочный день - сброс стрика
                    streak.currentDays = 0
                    storage.saveStreak(streak)
                    return
                }
            }
        }
    }
    
    func getStreakLevel() -> String {
        let streak = storage.loadStreak()
        let days = streak.currentDays
        
        if days >= 30 {
            return "Железный кот"
        } else if days >= 7 {
            return "Кот в форме"
        } else if days >= 3 {
            return "Малыш-котик"
        } else {
            return "Начинающий"
        }
    }
}

