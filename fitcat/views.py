import datetime
import random

from django.contrib import messages
from django.contrib.auth import authenticate, login, logout
from django.contrib.auth.decorators import login_required
from django.shortcuts import get_object_or_404, redirect, render
from django.urls import reverse
from django.db.models import Q

from .data import MOTIVATIONAL_QUOTES
from .forms import RegisterForm, AvatarForm
from .models import UserData, Food, Exercise, NutritionTask, TrainingTask
from .utils import (
    calculate_bmi,
    update_streak,
    sync_catalog_from_data,
    ensure_tasks_for_date,
    regenerate_tasks,
    calc_progress,
)


def _parse_date(value: str | None) -> datetime.date | None:
    if not value:
        return None
    try:
        return datetime.date.fromisoformat(value)
    except ValueError:
        return None


def signin(request):
    if request.user.is_authenticated:
        return redirect('home')

    if request.method == 'POST':
        email = request.POST['email']
        password = request.POST['password']
        user = authenticate(request, username=email.lower(), password=password)
        if user is not None:
            login(request, user)
            user_data = UserData.objects.get(user=user)
            current_date = datetime.date.today()
            streak = update_streak(user_data, current_date)
            request.session['streak'] = streak
            return redirect('home')
        else:
            messages.error(request, 'Неверные данные')

    return render(request, 'fitcat/signin.html')


def register(request):
    if request.method == 'POST':
        form = RegisterForm(request.POST)
        if form.is_valid():
            user = form.save(commit=False)
            user.username = form.cleaned_data['email'].lower()
            user.save()

            UserData.objects.create(
                user=user,
                height=form.cleaned_data['height'],
                weight=form.cleaned_data['weight'],
                age=form.cleaned_data['age'],
                gender=form.cleaned_data['gender'],
                goal=form.cleaned_data['goal'],
                streak=1,
                last_active=datetime.date.today()
            )

            login(request, user)
            request.session['streak'] = 1
            return redirect('home')
    else:
        form = RegisterForm()

    return render(request, 'fitcat/register.html', {'form': form})


@login_required
def home(request):
    user_data = get_object_or_404(UserData, user=request.user)

    sync_catalog_from_data()

    today = datetime.date.today()
    day = _parse_date(request.GET.get("date")) or _parse_date(request.session.get("selected_date")) or today
    request.session["selected_date"] = day.isoformat()

    ensure_tasks_for_date(request.user, user_data, day)

    nutrition_qs = NutritionTask.objects.filter(
        user=request.user, date=day
    ).select_related("food").order_by("id")

    nutrition_by_meal = {
        NutritionTask.MEAL_BREAKFAST: nutrition_qs.filter(meal_type=NutritionTask.MEAL_BREAKFAST),
        NutritionTask.MEAL_LUNCH: nutrition_qs.filter(meal_type=NutritionTask.MEAL_LUNCH),
        NutritionTask.MEAL_DINNER: nutrition_qs.filter(meal_type=NutritionTask.MEAL_DINNER),
    }

    training_tasks = TrainingTask.objects.filter(
        user=request.user, date=day
    ).select_related("exercise").order_by("id")

    quote = random.choice(MOTIVATIONAL_QUOTES)
    streak = request.session.get('streak', user_data.streak)

    progress = calc_progress(request.user, day)

    prev_date = (day - datetime.timedelta(days=1)).isoformat()
    next_date = (day + datetime.timedelta(days=1)).isoformat()

    return render(request, 'fitcat/home.html', {
        'nutrition_by_meal': nutrition_by_meal,
        'training_tasks': training_tasks,
        'quote': quote,
        'streak': streak,
        'progress': progress,
        'days_left': 7,
        'selected_date': day.isoformat(),
        'prev_date': prev_date,
        'next_date': next_date,
        'user_data': user_data,  # полезно для аватара в шапке, если используешь
    })


@login_required
def toggle_nutrition_task(request, task_id: int):
    if request.method != "POST":
        return redirect("home")
    task = get_object_or_404(NutritionTask, id=task_id, user=request.user)
    task.completed = not task.completed
    task.save(update_fields=["completed"])
    return redirect(f"{reverse('home')}?date={task.date.isoformat()}")


@login_required
def toggle_training_task(request, task_id: int):
    if request.method != "POST":
        return redirect("home")
    task = get_object_or_404(TrainingTask, id=task_id, user=request.user)
    task.completed = not task.completed
    task.save(update_fields=["completed"])
    return redirect(f"{reverse('home')}?date={task.date.isoformat()}")

@login_required
def move_nutrition_task(request, task_id: int):
    if request.method != "POST":
        return redirect("home")

    task = get_object_or_404(NutritionTask, id=task_id, user=request.user)

    meal_type = (request.POST.get("meal_type") or "").strip()
    allowed = {NutritionTask.MEAL_BREAKFAST, NutritionTask.MEAL_LUNCH, NutritionTask.MEAL_DINNER}
    if meal_type not in allowed:
        return redirect(f"{reverse('home')}?date={task.date.isoformat()}")

    task.meal_type = meal_type
    task.save(update_fields=["meal_type"])

    if request.headers.get("x-requested-with") == "XMLHttpRequest":
        return render(request, "fitcat/_empty.html", status=204)

    return redirect(f"{reverse('home')}?date={task.date.isoformat()}")


@login_required
def delete_nutrition_task(request, task_id: int):
    if request.method != "POST":
        return redirect("home")
    task = get_object_or_404(NutritionTask, id=task_id, user=request.user)
    day = task.date
    task.delete()
    return redirect(f"{reverse('home')}?date={day.isoformat()}")


@login_required
def delete_training_task(request, task_id: int):
    if request.method != "POST":
        return redirect("home")
    task = get_object_or_404(TrainingTask, id=task_id, user=request.user)
    day = task.date
    task.delete()
    return redirect(f"{reverse('home')}?date={day.isoformat()}")


@login_required
def add_food_to_day(request, food_id: int):
    if request.method != "POST":
        return redirect("foods")

    sync_catalog_from_data()
    day = _parse_date(request.POST.get("date")) or _parse_date(request.session.get("selected_date")) or datetime.date.today()

    food = get_object_or_404(Food, id=food_id)
    NutritionTask.objects.get_or_create(
        user=request.user,
        date=day,
        food=food,
        defaults={"meal_type": NutritionTask.MEAL_LUNCH},
    )
    return redirect(f"{reverse('home')}?date={day.isoformat()}")


@login_required
def add_exercise_to_day(request, exercise_id: int):
    if request.method != "POST":
        return redirect("exercises")

    sync_catalog_from_data()
    day = _parse_date(request.POST.get("date")) or _parse_date(request.session.get("selected_date")) or datetime.date.today()

    ex = get_object_or_404(Exercise, id=exercise_id)
    TrainingTask.objects.get_or_create(user=request.user, date=day, exercise=ex)

    return redirect(f"{reverse('home')}?date={day.isoformat()}")


@login_required
def edit_plan(request):
    user_data = get_object_or_404(UserData, user=request.user)

    today = datetime.date.today()
    day = _parse_date(request.GET.get("date")) or _parse_date(request.session.get("selected_date")) or today

    if request.method == "POST":
        new_goal = (request.POST.get("goal") or "").strip()
        horizon = int(request.POST.get("horizon", "1"))
        day_post = _parse_date(request.POST.get("date")) or day

        if new_goal in ["Похудеть", "Набрать мышцы", "Поддерживать форму"]:
            user_data.goal = new_goal
            user_data.save(update_fields=["goal"])

        sync_catalog_from_data()
        regenerate_tasks(request.user, user_data, start_day=day_post, days=horizon)

        request.session["selected_date"] = day_post.isoformat()
        return redirect(f"{reverse('home')}?date={day_post.isoformat()}")

    return render(request, "fitcat/edit_plan.html", {
        "user_data": user_data,
        "selected_date": day.isoformat(),
    })


@login_required
def catalog(request):
    user_data = get_object_or_404(UserData, user=request.user)
    return render(request, 'fitcat/catalog.html', {'user_data': user_data})


@login_required
def exercises(request):
    sync_catalog_from_data()

    q = (request.GET.get("q") or "").strip()
    level = (request.GET.get("level") or "").strip()

    exercises_qs = Exercise.objects.all()

    if q:
        exercises_qs = exercises_qs.filter(
            Q(name__icontains=q) |
            Q(description__icontains=q) |
            Q(type__icontains=q)
        )

    if level:
        exercises_qs = exercises_qs.filter(level__iexact=level)

    exercises_qs = exercises_qs.order_by("id")

    selected_date = request.session.get("selected_date") or datetime.date.today().isoformat()
    user_data = get_object_or_404(UserData, user=request.user)

    return render(request, 'fitcat/exercises.html', {
        'exercises': exercises_qs,
        'selected_date': selected_date,
        'q': q,
        'level': level,
        'user_data': user_data,
    })


@login_required
def exercise_detail(request, pk: int):
    sync_catalog_from_data()
    ex = get_object_or_404(Exercise, pk=pk)
    selected_date = request.session.get("selected_date") or datetime.date.today().isoformat()
    user_data = get_object_or_404(UserData, user=request.user)
    return render(request, 'fitcat/exercise_detail.html', {'ex': ex, 'selected_date': selected_date, 'user_data': user_data})


@login_required
def foods(request):
    sync_catalog_from_data()

    q = (request.GET.get("q") or "").strip()

    foods_qs = Food.objects.all()

    if q:
        foods_qs = foods_qs.filter(name__icontains=q)

    foods_qs = foods_qs.order_by("name")

    selected_date = request.session.get("selected_date") or datetime.date.today().isoformat()
    user_data = get_object_or_404(UserData, user=request.user)

    return render(request, 'fitcat/foods.html', {
        'foods': foods_qs,
        'selected_date': selected_date,
        'q': q,
        'user_data': user_data,
    })


@login_required
def profile(request):
    user_data = get_object_or_404(UserData, user=request.user)
    bmi = calculate_bmi(user_data.height, user_data.weight)
    streak = request.session.get('streak', user_data.streak)

    if request.method == 'POST':
        form = AvatarForm(request.POST, request.FILES, instance=user_data)
        if form.is_valid():
            form.save()
            return redirect('profile')
    else:
        form = AvatarForm(instance=user_data)

    return render(request, 'fitcat/profile.html', {
        'user_data': user_data,
        'bmi': bmi,
        'streak': streak,
        'form': form,
    })


def logout_view(request):
    logout(request)
    return redirect('signin')
