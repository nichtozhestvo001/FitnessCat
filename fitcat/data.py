FOODS = [
    {"name": "Яблоко", "calories": 52, "image_url": "https://via.placeholder.com/640x420?text=%D0%AF%D0%B1%D0%BB%D0%BE%D0%BA%D0%BE"},
    {"name": "Банан", "calories": 89, "image_url": "https://via.placeholder.com/640x420?text=%D0%91%D0%B0%D0%BD%D0%B0%D0%BD"},
    {"name": "Овсянка", "calories": 150, "image_url": "https://via.placeholder.com/640x420?text=%D0%9E%D0%B2%D1%81%D1%8F%D0%BD%D0%BA%D0%B0"},
    {"name": "Греческий йогурт", "calories": 120, "image_url": "https://via.placeholder.com/640x420?text=%D0%93%D1%80%D0%B5%D1%87%D0%B5%D1%81%D0%BA%D0%B8%D0%B9+%D0%B9%D0%BE%D0%B3%D1%83%D1%80%D1%82"},
    {"name": "Яйца (2 шт.)", "calories": 140, "image_url": "https://via.placeholder.com/640x420?text=%D0%AF%D0%B9%D1%86%D0%B0"},
    {"name": "Куриная грудка", "calories": 165, "image_url": "https://via.placeholder.com/640x420?text=%D0%9A%D1%83%D1%80%D0%B8%D1%86%D0%B0"},
    {"name": "Тунец (консервы)", "calories": 132, "image_url": "https://via.placeholder.com/640x420?text=%D0%A2%D1%83%D0%BD%D0%B5%D1%86"},
    {"name": "Лосось", "calories": 208, "image_url": "https://via.placeholder.com/640x420?text=%D0%9B%D0%BE%D1%81%D0%BE%D1%81%D1%8C"},
    {"name": "Рис (варёный)", "calories": 130, "image_url": "https://via.placeholder.com/640x420?text=%D0%A0%D0%B8%D1%81"},
    {"name": "Гречка (варёная)", "calories": 110, "image_url": "https://via.placeholder.com/640x420?text=%D0%93%D1%80%D0%B5%D1%87%D0%BA%D0%B0"},
    {"name": "Паста (варёная)", "calories": 157, "image_url": "https://via.placeholder.com/640x420?text=%D0%9F%D0%B0%D1%81%D1%82%D0%B0"},
    {"name": "Авокадо", "calories": 160, "image_url": "https://via.placeholder.com/640x420?text=%D0%90%D0%B2%D0%BE%D0%BA%D0%B0%D0%B4%D0%BE"},
    {"name": "Орехи (30 г)", "calories": 180, "image_url": "https://via.placeholder.com/640x420?text=%D0%9E%D1%80%D0%B5%D1%85%D0%B8"},
    {"name": "Салат овощной", "calories": 120, "image_url": "https://via.placeholder.com/640x420?text=%D0%A1%D0%B0%D0%BB%D0%B0%D1%82"},
    {"name": "Творог", "calories": 150, "image_url": "https://via.placeholder.com/640x420?text=%D0%A2%D0%B2%D0%BE%D1%80%D0%BE%D0%B3"},
    {"name": "Протеиновый батончик", "calories": 220, "image_url": "https://via.placeholder.com/640x420?text=%D0%9F%D1%80%D0%BE%D1%82%D0%B5%D0%B8%D0%BD"},
    {"name": "Овощи на пару", "calories": 80, "image_url": "https://via.placeholder.com/640x420?text=%D0%9E%D0%B2%D0%BE%D1%89%D0%B8"},
    {"name": "Суп (лёгкий)", "calories": 140, "image_url": "https://via.placeholder.com/640x420?text=%D0%A1%D1%83%D0%BF"},
]

MOTIVATIONAL_QUOTES = [
    "Ты справишься!",
    "Каждый день — шаг к цели.",
    "Не сдавайся, котик верит в тебя!",
    "Стабильность важнее идеальности.",
    "Сделай сегодня хоть чуть-чуть.",
]

EXERCISES = [
    # Strength
    {
        "name": "Отжимания",
        "image_url": "https://via.placeholder.com/800x500?text=%D0%9E%D1%82%D0%B6%D0%B8%D0%BC%D0%B0%D0%BD%D0%B8%D1%8F",
        "description": "Упражнение для укрепления верхней части тела.",
        "instructions": ["Лягте лицом вниз.", "Руки на ширине плеч.", "Отожмитесь, выпрямляя руки.", "Вернитесь вниз."],
        "level": "BEGINNER",
        "calories": 150,
        "type": "Strength"
    },
    {
        "name": "Приседания",
        "image_url": "https://via.placeholder.com/800x500?text=%D0%9F%D1%80%D0%B8%D1%81%D0%B5%D0%B4%D0%B0%D0%BD%D0%B8%D1%8F",
        "description": "Ноги и ягодицы.",
        "instructions": ["Ноги на ширине плеч.", "Сядьте назад, колени вперёд не заваливайте.", "Поднимитесь."],
        "level": "BEGINNER",
        "calories": 180,
        "type": "Strength"
    },
    {
        "name": "Выпады",
        "image_url": "https://via.placeholder.com/800x500?text=%D0%92%D1%8B%D0%BF%D0%B0%D0%B4%D1%8B",
        "description": "Ноги и баланс.",
        "instructions": ["Шаг вперёд.", "Опуститесь до прямого угла.", "Поднимитесь.", "Смените ногу."],
        "level": "BEGINNER",
        "calories": 160,
        "type": "Strength"
    },
    {
        "name": "Тяга в наклоне (резинка/гантели)",
        "image_url": "https://via.placeholder.com/800x500?text=%D0%A2%D1%8F%D0%B3%D0%B0",
        "description": "Спина и руки.",
        "instructions": ["Наклонитесь с ровной спиной.", "Потяните к поясу.", "Опустите контролируемо."],
        "level": "INTERMEDIATE",
        "calories": 170,
        "type": "Strength"
    },

    # Core
    {
        "name": "Планка",
        "image_url": "https://via.placeholder.com/800x500?text=%D0%9F%D0%BB%D0%B0%D0%BD%D0%BA%D0%B0",
        "description": "Крепкий корпус (пресс/спина).",
        "instructions": ["Локти под плечами.", "Тело прямое.", "Дышите.", "20–60 секунд."],
        "level": "BEGINNER",
        "calories": 100,
        "type": "Core"
    },
    {
        "name": "Скручивания",
        "image_url": "https://via.placeholder.com/800x500?text=%D0%A1%D0%BA%D1%80%D1%83%D1%87%D0%B8%D0%B2%D0%B0%D0%BD%D0%B8%D1%8F",
        "description": "Пресс.",
        "instructions": ["Лягте на спину.", "Подкрутите плечи вверх.", "Не тяните шею."],
        "level": "BEGINNER",
        "calories": 120,
        "type": "Core"
    },
    {
        "name": "Боковая планка",
        "image_url": "https://via.placeholder.com/800x500?text=%D0%91%D0%BE%D0%BA%D0%BE%D0%B2%D0%B0%D1%8F+%D0%BF%D0%BB%D0%B0%D0%BD%D0%BA%D0%B0",
        "description": "Косые мышцы и стабилизация.",
        "instructions": ["Локоть под плечом.", "Таз вверх.", "Держите линию тела."],
        "level": "INTERMEDIATE",
        "calories": 110,
        "type": "Core"
    },

    # Cardio
    {
        "name": "Бёрпи",
        "image_url": "https://via.placeholder.com/800x500?text=%D0%91%D1%91%D1%80%D0%BF%D0%B8",
        "description": "Интенсивное кардио на всё тело.",
        "instructions": ["Присед.", "Упор лёжа.", "Отжимание (опц.).", "Прыжок вверх."],
        "level": "ADVANCED",
        "calories": 300,
        "type": "Cardio"
    },
    {
        "name": "Скакалка (1–3 мин)",
        "image_url": "https://via.placeholder.com/800x500?text=%D0%A1%D0%BA%D0%B0%D0%BA%D0%B0%D0%BB%D0%BA%D0%B0",
        "description": "Кардио и координация.",
        "instructions": ["Прыжки в комфортном темпе.", "Держите корпус.", "Мягко приземляйтесь."],
        "level": "BEGINNER",
        "calories": 220,
        "type": "Cardio"
    },
    {
        "name": "Бег на месте (2–5 мин)",
        "image_url": "https://via.placeholder.com/800x500?text=%D0%91%D0%B5%D0%B3+%D0%BD%D0%B0+%D0%BC%D0%B5%D1%81%D1%82%D0%B5",
        "description": "Лёгкое кардио.",
        "instructions": ["Бегите на месте.", "Поднимайте колени умеренно.", "Дышите ровно."],
        "level": "BEGINNER",
        "calories": 200,
        "type": "Cardio"
    },
]
