from .models import DayPlanSeed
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
    Синхронизация с data.py:
    - добавляет новые позиции по имени
    - обновляет поля (calories/image_url/...)
    - удаляет из БД то, чего больше нет в data.py (по имени)
    """
    # --- FOODS ---
    data_food_names = set()
    for item in FOODS:
        name = (item.get("name") or "").strip()
        if not name:
            continue

        data_food_names.add(name)
        Food.objects.update_or_create(
            name=name,
            defaults={
                "calories": int(item.get("calories") or 0),
                "image_url": (item.get("image_url") or "").strip(),
            },
        )

    # Удаляем продукты, которых больше нет в data.py
    Food.objects.exclude(name__in=data_food_names).delete()

    # --- EXERCISES ---
    data_ex_names = set()
    for item in EXERCISES:
        name = (item.get("name") or "").strip()
        if not name:
            continue

        data_ex_names.add(name)
        Exercise.objects.update_or_create(
            name=name,
            defaults={
                "image_url": (item.get("image_url") or "").strip(),
                "description": item.get("description") or "",
                "instructions": item.get("instructions") or [],
                "level": (item.get("level") or "").strip(),
                "calories": int(item.get("calories") or 0),
                "type": (item.get("type") or "").strip(),
            },
        )

    # Удаляем упражнения, которых больше нет в data.py
    Exercise.objects.exclude(name__in=data_ex_names).delete()

def _get_day_seed(user_id: int, day: datetime.date) -> str:
    obj, _ = DayPlanSeed.objects.get_or_create(user_id=user_id, date=day, defaults={"seed": "0"})
    return obj.seed


def _rng_for_user_date(user_id: int, day: datetime.date) -> random.Random:
    seed_extra = _get_day_seed(user_id, day)
    seed = f"{user_id}:{day.isoformat()}:{seed_extra}"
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
    """
    Старое API оставляем, но дальше его не используем напрямую.
    """
    rng = _rng_for_user_date(user_id, day)
    foods = list(Food.objects.all())
    rng.shuffle(foods)
    return foods[:limit]


def _pick_foods_for_target(goal: str, day: datetime.date, user_id: int, target: int, max_items: int = 5):
    rng = _rng_for_user_date(user_id, day)
    foods = list(Food.objects.all())
    if not foods:
        return []

    # Для стабильности результата
    rng.shuffle(foods)

    best = []
    best_diff = 10**9
    attempts = 250
    n = len(foods)

    for _ in range(attempts):
        k = rng.randint(1, min(max_items, n))
        # случайная комбинация без повторов
        combo = rng.sample(foods, k=k)
        total = sum(f.calories for f in combo)
        diff = abs(total - target)

        if diff < best_diff or (diff == best_diff and len(combo) < len(best)):
            best = combo
            best_diff = diff

            if best_diff <= 10:
                break

    best_total = sum(f.calories for f in best)
    if len(best) < max_items:
        remaining = [f for f in foods if f not in best]
        remaining.sort(key=lambda f: abs((best_total + f.calories) - target))
        for f in remaining:
            if len(best) >= max_items:
                break
            candidate_total = best_total + f.calories
            cand_diff = abs(candidate_total - target)
            if cand_diff <= best_diff:
                best.append(f)
                best_total = candidate_total
                best_diff = cand_diff

    return best[:max_items]


def pick_daily_meals(goal: str, day: datetime.date, user_id: int):
    return {
        NutritionTask.MEAL_BREAKFAST: _pick_foods_for_target(goal, day, user_id, target=500, max_items=5),
        NutritionTask.MEAL_LUNCH: _pick_foods_for_target(goal, day, user_id, target=800, max_items=5),
        NutritionTask.MEAL_DINNER: _pick_foods_for_target(goal, day, user_id, target=700, max_items=5),
    }


def ensure_tasks_for_date(user, user_data, day: datetime.date):
    """
    Создаёт задачи на дату, если задач нет совсем (ни питания, ни тренировок).
    """
    if NutritionTask.objects.filter(user=user, date=day).exists() or TrainingTask.objects.filter(user=user, date=day).exists():
        return

    meals = pick_daily_meals(user_data.goal, day, user.id)
    for meal_type, foods in meals.items():
        for food in foods:
            NutritionTask.objects.get_or_create(
                user=user,
                date=day,
                food=food,
                defaults={"meal_type": meal_type},
            )

    for ex in _pick_exercises(user_data.goal, day, user.id, limit=3):
        TrainingTask.objects.get_or_create(user=user, date=day, exercise=ex)


def regenerate_tasks(user, user_data, start_day: datetime.date, days: int = 1):
    for i in range(days):
        day = start_day + datetime.timedelta(days=i)

        # 1) меняем seed
        new_seed = f"{datetime.datetime.utcnow().timestamp()}:{random.randint(1, 10**9)}"
        DayPlanSeed.objects.update_or_create(
            user=user,
            date=day,
            defaults={"seed": new_seed},
        )

        # 2) удаляем старые задачи
        NutritionTask.objects.filter(user=user, date=day).delete()
        TrainingTask.objects.filter(user=user, date=day).delete()

        # 3) создаём новые (уже с новым seed)
        ensure_tasks_for_date(user, user_data, day)



def calc_progress(user, day: datetime.date) -> int:
    total = NutritionTask.objects.filter(user=user, date=day).count() + TrainingTask.objects.filter(user=user, date=day).count()
    done = NutritionTask.objects.filter(user=user, date=day, completed=True).count() + TrainingTask.objects.filter(user=user, date=day, completed=True).count()
    if total == 0:
        return 0
    return int(done * 100 / total)
