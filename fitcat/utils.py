import datetime


def calculate_bmi(height, weight):
    return round(weight / (height / 100) ** 2, 2)


def generate_training_plan(user_data):
    goal = user_data.goal
    if goal == "Похудеть":
        return ["Бег 5 км", "100 приседаний", "Планка 1 минута"]
    elif goal == "Набрать мышцы":
        return ["Жим лежа", "Подтягивания", "Приседания с весом"]
    else:
        return ["Йога", "Растяжка", "Прогулка"]


def generate_nutrition_plan(user_data):
    goal = user_data.goal
    if goal == "Похудеть":
        return ["Салат (200 ккал)", "Вода (0 ккал)", "Яблоко (52 ккал)"]
    elif goal == "Набрать мышцы":
        return ["Протеиновый шейк (300 ккал)", "Курица (250 ккал)", "Орехи (150 ккал)"]
    else:
        return ["Овсянка (150 ккал)", "Фрукты (100 ккал)", "Йогурт (120 ккал)"]


def update_streak(user_data, current_date):
    if not user_data.last_active:
        user_data.last_active = current_date - datetime.timedelta(days=1)

    last_active = user_data.last_active

    if current_date == last_active:
        return user_data.streak
    elif current_date == last_active + datetime.timedelta(days=1):
        user_data.streak += 1
    else:
        user_data.streak = 1

    user_data.last_active = current_date
    user_data.save()
    return user_data.streak