import datetime
import random

from .data import FOODS, EXERCISES
from .models import Food, Exercise, NutritionTask, TrainingTask


def calculate_bmi(height, weight):
    return round(weight / (height / 100) ** 2, 2)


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


def sync_catalog_from_data():
    """
    ВАЖНО: не только 'если пусто', а реально синхронизирует:
    - добавляет новые позиции по имени
    - обновляет calories/image_url (по желанию — тут обновляем)
    """
    for item in FOODS:
        name = (item.get("name") or "").strip()
        if not name:
            continue
        Food.objects.update_or_create(
            name=name,
            defaults={
                "calories": int(item.get("calories") or 0),
                "image_url": item.get("image_url") or "",
            },
        )

    for item in EXERCISES:
        name = (item.get("name") or "").strip()
        if not name:
            continue
        Exercise.objects.update_or_create(
            name=name,
            defaults={
                "image_url": item.get("image_url") or "",
                "description": item.get("description") or "",
                "instructions": item.get("instructions") or [],
                "level": item.get("level") or "",
                "calories": int(item.get("calories") or 0),
                "type": item.get("type") or "",
            },
        )


def _rng_for_user_date(user_id: int, day: datetime.date) -> random.Random:
    # Дет-ерминированная "случайность": у одного юзера на одну дату будет один и тот же план,
    # но на другую дату — другой.
    seed = f"{user_id}:{day.isoformat()}"
    return random.Random(seed)


def _pick_exercises(goal: str, day: datetime.date, user_id: int, limit: int = 3):
    rng = _rng_for_user_date(user_id, day)

    all_qs = list(Exercise.objects.all())
    if not all_qs:
        return []

    # Фильтр по цели
    if goal == "Похудеть":
        preferred = [e for e in all_qs if (e.type or "").lower() in ("cardio", "core") or "cardio" in (e.type or "").lower()]
    elif goal == "Набрать мышцы":
        preferred = [e for e in all_qs if "strength" in (e.type or "").lower()]
    else:
        preferred = all_qs[:]

    # Если мало — дополним из общего списка
    rng.shuffle(preferred)
    selected = preferred[:limit]

    if len(selected) < limit:
        remaining = [e for e in all_qs if e not in selected]
        rng.shuffle(remaining)
        selected += remaining[: (limit - len(selected))]

    return selected[:limit]


def _pick_foods(goal: str, day: datetime.date, user_id: int, limit: int = 3):
    rng = _rng_for_user_date(user_id, day)
    foods = list(Food.objects.all())
    if not foods:
        return []

    # Для прототипа: просто случайный набор, но можно примитивно учитывать цель:
    # похудеть -> меньше калорий; мышцы -> больше белка (нет макросов), поэтому оставляем просто случайно
    rng.shuffle(foods)
    return foods[:limit]


def ensure_tasks_for_date(user, user_data, day: datetime.date):
    """
    Создаёт задачи на дату, если задач нет совсем (ни питания, ни тренировок).
    """
    if NutritionTask.objects.filter(user=user, date=day).exists() or TrainingTask.objects.filter(user=user, date=day).exists():
        return

    for food in _pick_foods(user_data.goal, day, user.id, limit=3):
        NutritionTask.objects.get_or_create(user=user, date=day, food=food)

    for ex in _pick_exercises(user_data.goal, day, user.id, limit=3):
        TrainingTask.objects.get_or_create(user=user, date=day, exercise=ex)


def regenerate_tasks(user, user_data, start_day: datetime.date, days: int = 1):
    """
    Удаляет и пересоздаёт план на диапазон дней.
    """
    for i in range(days):
        day = start_day + datetime.timedelta(days=i)
        NutritionTask.objects.filter(user=user, date=day).delete()
        TrainingTask.objects.filter(user=user, date=day).delete()
        ensure_tasks_for_date(user, user_data, day)


def calc_progress(user, day: datetime.date) -> int:
    total = NutritionTask.objects.filter(user=user, date=day).count() + TrainingTask.objects.filter(user=user, date=day).count()
    done = NutritionTask.objects.filter(user=user, date=day, completed=True).count() + TrainingTask.objects.filter(user=user, date=day, completed=True).count()
    if total == 0:
        return 0
    return int(done * 100 / total)
