//
//  DataService.swift
//  fitcat
//
//  Created by Stepan Bondarenko on 23.11.2025.
//

import Foundation

class DataService {
    static let shared = DataService()
    
    private init() {}
    
    func initializeDefaultData() {
        let storage = StorageService.shared
        
        // Проверяем, не инициализированы ли уже данные
        if !storage.loadExercises().isEmpty {
            return
        }
        
        // Создаем базовые упражнения
        let exercises = createDefaultExercises()
        storage.saveExercises(exercises)
        
        // Создаем базовые блюда
        let dishes = createDefaultDishes()
        storage.saveDishes(dishes)
    }
    
    private func createDefaultExercises() -> [Exercise] {
        var exercises: [Exercise] = []
        
        // Упражнения для похудения
        exercises.append(Exercise(
            name: "Приседания",
            description: "Базовое упражнение для ног и ягодиц",
            muscleGroup: .legs,
            level: .beginner,
            goal: .loseWeight,
            equipment: .none,
            technique: ["Встаньте прямо, ноги на ширине плеч", "Опуститесь вниз, сгибая колени", "Вернитесь в исходное положение"],
            recommendations: "Держите спину прямой, колени не должны выходить за носки",
            defaultSets: 3,
            defaultReps: 15
        ))
        
        exercises.append(Exercise(
            name: "Отжимания",
            description: "Упражнение для груди, плеч и трицепсов",
            muscleGroup: .chest,
            level: .beginner,
            goal: .loseWeight,
            equipment: .none,
            technique: ["Примите упор лежа", "Опуститесь вниз, сгибая локти", "Отожмитесь в исходное положение"],
            recommendations: "Держите тело прямым, не прогибайтесь в пояснице",
            defaultSets: 3,
            defaultReps: 12
        ))
        
        exercises.append(Exercise(
            name: "Планка",
            description: "Статическое упражнение для пресса и всего тела",
            muscleGroup: .fullBody,
            level: .beginner,
            goal: .loseWeight,
            equipment: .none,
            technique: ["Примите упор лежа на предплечьях", "Держите тело прямым", "Напрягите пресс"],
            recommendations: "Не опускайте таз, дышите ровно",
            defaultSets: 3,
            defaultDuration: 30
        ))
        
        exercises.append(Exercise(
            name: "Берпи",
            description: "Кардио упражнение высокой интенсивности",
            muscleGroup: .fullBody,
            level: .intermediate,
            goal: .loseWeight,
            equipment: .none,
            technique: ["Присядьте, руки на пол", "Отпрыгните в планку", "Вернитесь в присед", "Выпрыгните вверх"],
            recommendations: "Выполняйте в комфортном темпе",
            defaultSets: 3,
            defaultReps: 10
        ))
        
        // Упражнения для набора массы
        exercises.append(Exercise(
            name: "Приседания с прыжком",
            description: "Взрывное упражнение для ног",
            muscleGroup: .legs,
            level: .intermediate,
            goal: .gainMass,
            equipment: .none,
            technique: ["Выполните приседание", "Взрывно выпрыгните вверх", "Мягко приземлитесь"],
            recommendations: "Контролируйте приземление",
            defaultSets: 4,
            defaultReps: 10
        ))
        
        exercises.append(Exercise(
            name: "Отжимания с паузой",
            description: "Усиленный вариант отжиманий",
            muscleGroup: .chest,
            level: .intermediate,
            goal: .gainMass,
            equipment: .none,
            technique: ["Выполните отжимание", "Задержитесь в нижней точке на 2 секунды", "Медленно поднимитесь"],
            recommendations: "Фокусируйтесь на медленном выполнении",
            defaultSets: 4,
            defaultReps: 8
        ))
        
        // Упражнения для поддержания формы
        exercises.append(Exercise(
            name: "Выпады",
            description: "Упражнение для ног и ягодиц",
            muscleGroup: .legs,
            level: .beginner,
            goal: .maintain,
            equipment: .none,
            technique: ["Сделайте шаг вперед", "Опуститесь вниз, сгибая оба колена", "Вернитесь в исходное положение"],
            recommendations: "Колено передней ноги не должно выходить за носок",
            defaultSets: 2,
            defaultReps: 12
        ))
        
        exercises.append(Exercise(
            name: "Подъемы на носки",
            description: "Упражнение для икр",
            muscleGroup: .legs,
            level: .beginner,
            goal: .maintain,
            equipment: .none,
            technique: ["Встаньте прямо", "Поднимитесь на носки", "Опуститесь вниз"],
            recommendations: "Выполняйте медленно и контролируемо",
            defaultSets: 2,
            defaultReps: 20
        ))
        
        // Дополнительные упражнения для разных групп мышц
        
        // Для спины
        exercises.append(Exercise(
            name: "Супермен",
            description: "Упражнение для укрепления спины",
            muscleGroup: .back,
            level: .beginner,
            goal: .health,
            equipment: .none,
            technique: ["Лягте на живот", "Поднимите руки и ноги одновременно", "Задержитесь на 2 секунды", "Опуститесь"],
            recommendations: "Не запрокидывайте голову",
            defaultSets: 3,
            defaultReps: 12
        ))
        
        exercises.append(Exercise(
            name: "Обратные отжимания",
            description: "Упражнение для спины и задних дельт",
            muscleGroup: .back,
            level: .intermediate,
            goal: .gainMass,
            equipment: .none,
            technique: ["Встаньте прямо", "Разведите руки в стороны", "Сведите лопатки", "Вернитесь в исходное положение"],
            recommendations: "Держите корпус прямым",
            defaultSets: 3,
            defaultReps: 15
        ))
        
        // Для ягодиц
        exercises.append(Exercise(
            name: "Ягодичный мостик",
            description: "Упражнение для ягодиц и задней поверхности бедра",
            muscleGroup: .glutes,
            level: .beginner,
            goal: .loseWeight,
            equipment: .none,
            technique: ["Лягте на спину, согните ноги", "Поднимите таз вверх", "Напрягите ягодицы", "Опуститесь"],
            recommendations: "Не прогибайте поясницу слишком сильно",
            defaultSets: 3,
            defaultReps: 15
        ))
        
        exercises.append(Exercise(
            name: "Болгарские приседания",
            description: "Упражнение для ног и ягодиц",
            muscleGroup: .glutes,
            level: .intermediate,
            goal: .gainMass,
            equipment: .none,
            technique: ["Поставьте заднюю ногу на возвышение", "Приседайте на передней ноге", "Вернитесь в исходное положение"],
            recommendations: "Колено не должно выходить за носок",
            defaultSets: 3,
            defaultReps: 12
        ))
        
        // Для плеч
        exercises.append(Exercise(
            name: "Отжимания в стойке на руках",
            description: "Продвинутое упражнение для плеч",
            muscleGroup: .shoulders,
            level: .advanced,
            goal: .gainMass,
            equipment: .none,
            technique: ["Встаньте в стойку на руках у стены", "Опуститесь, сгибая локти", "Отожмитесь вверх"],
            recommendations: "Только для продвинутых",
            defaultSets: 3,
            defaultReps: 5
        ))
        
        exercises.append(Exercise(
            name: "Пике (отжимания)",
            description: "Упражнение для плеч",
            muscleGroup: .shoulders,
            level: .intermediate,
            goal: .maintain,
            equipment: .none,
            technique: ["Примите упор лежа, поднимите таз", "Опуститесь головой вниз", "Отожмитесь"],
            recommendations: "Держите ноги прямыми",
            defaultSets: 3,
            defaultReps: 10
        ))
        
        // Для пресса
        exercises.append(Exercise(
            name: "Скручивания",
            description: "Базовое упражнение для пресса",
            muscleGroup: .abs,
            level: .beginner,
            goal: .loseWeight,
            equipment: .none,
            technique: ["Лягте на спину, согните ноги", "Поднимите корпус к коленям", "Опуститесь"],
            recommendations: "Не тяните шею руками",
            defaultSets: 3,
            defaultReps: 15
        ))
        
        exercises.append(Exercise(
            name: "Велосипед",
            description: "Упражнение для пресса и косых мышц",
            muscleGroup: .abs,
            level: .beginner,
            goal: .health,
            equipment: .none,
            technique: ["Лягте на спину", "Поднимите ноги", "Выполняйте круговые движения ногами"],
            recommendations: "Держите поясницу прижатой к полу",
            defaultSets: 3,
            defaultDuration: 30
        ))
        
        // Для всего тела
        exercises.append(Exercise(
            name: "Горные альпинисты",
            description: "Кардио упражнение для всего тела",
            muscleGroup: .fullBody,
            level: .intermediate,
            goal: .loseWeight,
            equipment: .none,
            technique: ["Примите упор лежа", "Поочередно подтягивайте колени к груди", "Выполняйте в быстром темпе"],
            recommendations: "Держите корпус прямым",
            defaultSets: 3,
            defaultDuration: 30
        ))
        
        exercises.append(Exercise(
            name: "Прыжки с приседанием",
            description: "Взрывное упражнение для всего тела",
            muscleGroup: .fullBody,
            level: .intermediate,
            goal: .loseWeight,
            equipment: .none,
            technique: ["Выполните приседание", "Выпрыгните вверх", "Мягко приземлитесь"],
            recommendations: "Контролируйте приземление",
            defaultSets: 3,
            defaultReps: 12
        ))
        
        // Для здоровья
        exercises.append(Exercise(
            name: "Растяжка кошки-коровы",
            description: "Упражнение для мобильности позвоночника",
            muscleGroup: .back,
            level: .beginner,
            goal: .health,
            equipment: .none,
            technique: ["Встаньте на четвереньки", "Прогните спину вверх (кошка)", "Прогните спину вниз (корова)"],
            recommendations: "Выполняйте медленно",
            defaultSets: 2,
            defaultReps: 10
        ))
        
        exercises.append(Exercise(
            name: "Птица-собака",
            description: "Упражнение для баланса и стабильности",
            muscleGroup: .fullBody,
            level: .beginner,
            goal: .health,
            equipment: .none,
            technique: ["Встаньте на четвереньки", "Поднимите противоположные руку и ногу", "Задержитесь", "Вернитесь"],
            recommendations: "Держите корпус стабильным",
            defaultSets: 2,
            defaultReps: 10
        ))
        
        return exercises
    }
    
    private func createDefaultDishes() -> [Dish] {
        var dishes: [Dish] = []
        
        // Блюда для похудения - Завтраки
        dishes.append(Dish(
            name: "Овсянка с ягодами",
            calories: 250,
            protein: 8,
            fat: 5,
            carbs: 45,
            portion: 200,
            ingredients: ["Овсяные хлопья 50г", "Молоко 100мл", "Ягоды 50г", "Мед 1 ч.л."],
            steps: ["Сварите овсянку на молоке", "Добавьте ягоды и мед"],
            goal: .loseWeight,
            mealType: .breakfast
        ))
        
        dishes.append(Dish(
            name: "Греческий йогурт с орехами",
            calories: 200,
            protein: 15,
            fat: 8,
            carbs: 20,
            portion: 150,
            ingredients: ["Греческий йогурт 150г", "Грецкие орехи 20г", "Мед 1 ч.л."],
            steps: ["Выложите йогурт в миску", "Добавьте орехи и мед"],
            goal: .loseWeight,
            mealType: .breakfast
        ))
        
        // Блюда для похудения - Обеды
        dishes.append(Dish(
            name: "Куриная грудка с овощами",
            calories: 350,
            protein: 40,
            fat: 8,
            carbs: 25,
            portion: 250,
            ingredients: ["Куриная грудка 150г", "Овощи 200г", "Оливковое масло 1 ст.л."],
            steps: ["Обжарьте куриную грудку", "Добавьте овощи и потушите"],
            goal: .loseWeight,
            mealType: .lunch
        ))
        
        dishes.append(Dish(
            name: "Салат с тунцом",
            calories: 280,
            protein: 35,
            fat: 10,
            carbs: 15,
            portion: 200,
            ingredients: ["Тунец консервированный 100г", "Листья салата 100г", "Оливковое масло 1 ст.л.", "Лимон"],
            steps: ["Смешайте тунец с салатом", "Заправьте маслом и лимоном"],
            goal: .loseWeight,
            mealType: .lunch
        ))
        
        // Блюда для похудения - Ужины
        dishes.append(Dish(
            name: "Рыба на пару с овощами",
            calories: 300,
            protein: 35,
            fat: 8,
            carbs: 20,
            portion: 250,
            ingredients: ["Филе рыбы 150г", "Овощи 150г", "Лимон", "Зелень"],
            steps: ["Приготовьте рыбу на пару", "Подайте с овощами и лимоном"],
            goal: .loseWeight,
            mealType: .dinner
        ))
        
        dishes.append(Dish(
            name: "Овощной суп",
            calories: 180,
            protein: 8,
            fat: 5,
            carbs: 30,
            portion: 300,
            ingredients: ["Овощи 300г", "Куриный бульон 200мл", "Зелень"],
            steps: ["Сварите овощи в бульоне", "Добавьте зелень"],
            goal: .loseWeight,
            mealType: .dinner
        ))
        
        // Блюда для набора массы - Завтраки
        dishes.append(Dish(
            name: "Омлет с сыром",
            calories: 450,
            protein: 30,
            fat: 25,
            carbs: 15,
            portion: 250,
            ingredients: ["Яйца 3 шт", "Сыр 50г", "Молоко 50мл"],
            steps: ["Взбейте яйца с молоком", "Обжарьте на сковороде", "Добавьте сыр"],
            goal: .gainMass,
            mealType: .breakfast
        ))
        
        dishes.append(Dish(
            name: "Творожная запеканка",
            calories: 400,
            protein: 35,
            fat: 15,
            carbs: 35,
            portion: 250,
            ingredients: ["Творог 200г", "Яйца 2 шт", "Мука 50г", "Сахар 30г"],
            steps: ["Смешайте все ингредиенты", "Запеките в духовке 30 минут"],
            goal: .gainMass,
            mealType: .breakfast
        ))
        
        // Блюда для набора массы - Обеды
        dishes.append(Dish(
            name: "Паста с мясом",
            calories: 600,
            protein: 35,
            fat: 20,
            carbs: 70,
            portion: 300,
            ingredients: ["Паста 150г", "Фарш 150г", "Томатный соус 100мл"],
            steps: ["Сварите пасту", "Обжарьте фарш", "Смешайте с соусом"],
            goal: .gainMass,
            mealType: .lunch
        ))
        
        dishes.append(Dish(
            name: "Говядина с рисом",
            calories: 650,
            protein: 45,
            fat: 22,
            carbs: 65,
            portion: 350,
            ingredients: ["Говядина 200г", "Рис 150г", "Овощи 100г"],
            steps: ["Обжарьте говядину", "Сварите рис", "Подайте вместе с овощами"],
            goal: .gainMass,
            mealType: .lunch
        ))
        
        // Блюда для набора массы - Ужины
        dishes.append(Dish(
            name: "Куриные бедра с картофелем",
            calories: 550,
            protein: 40,
            fat: 25,
            carbs: 45,
            portion: 300,
            ingredients: ["Куриные бедра 200г", "Картофель 200г", "Овощи 100г"],
            steps: ["Запеките курицу и картофель", "Подайте с овощами"],
            goal: .gainMass,
            mealType: .dinner
        ))
        
        // Блюда для поддержания формы
        dishes.append(Dish(
            name: "Салат с курицей",
            calories: 320,
            protein: 30,
            fat: 12,
            carbs: 25,
            portion: 250,
            ingredients: ["Куриная грудка 150г", "Листья салата 100г", "Оливковое масло", "Овощи"],
            steps: ["Отварите курицу", "Смешайте с салатом и овощами", "Заправьте маслом"],
            goal: .maintain,
            mealType: .lunch
        ))
        
        dishes.append(Dish(
            name: "Лосось с овощами",
            calories: 380,
            protein: 35,
            fat: 18,
            carbs: 20,
            portion: 250,
            ingredients: ["Лосось 150г", "Овощи 150г", "Оливковое масло"],
            steps: ["Запеките лосось", "Подайте с овощами"],
            goal: .maintain,
            mealType: .dinner
        ))
        
        // Блюда для здоровья
        dishes.append(Dish(
            name: "Смузи-боул",
            calories: 250,
            protein: 12,
            fat: 8,
            carbs: 35,
            portion: 300,
            ingredients: ["Бананы 1 шт", "Ягоды 100г", "Йогурт 100мл", "Орехи 20г"],
            steps: ["Взбейте бананы и ягоды", "Выложите в миску", "Добавьте йогурт и орехи"],
            goal: .health,
            mealType: .breakfast
        ))
        
        dishes.append(Dish(
            name: "Овощной салат с авокадо",
            calories: 280,
            protein: 8,
            fat: 20,
            carbs: 22,
            portion: 200,
            ingredients: ["Авокадо 1 шт", "Помидоры 100г", "Огурцы 100г", "Оливковое масло"],
            steps: ["Нарежьте овощи", "Добавьте авокадо", "Заправьте маслом"],
            goal: .health,
            mealType: .lunch
        ))
        
        // Перекусы
        dishes.append(Dish(
            name: "Протеиновый коктейль",
            calories: 200,
            protein: 25,
            fat: 5,
            carbs: 15,
            portion: 250,
            ingredients: ["Протеин 30г", "Молоко 200мл", "Бананы 50г"],
            steps: ["Смешайте все ингредиенты в блендере"],
            goal: .gainMass,
            mealType: .snack
        ))
        
        dishes.append(Dish(
            name: "Орехи и сухофрукты",
            calories: 180,
            protein: 6,
            fat: 12,
            carbs: 15,
            portion: 50,
            ingredients: ["Миндаль 30г", "Изюм 20г"],
            steps: ["Смешайте орехи и сухофрукты"],
            goal: .health,
            mealType: .snack
        ))
        
        return dishes
    }
}

