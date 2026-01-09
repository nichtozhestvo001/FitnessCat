from django.shortcuts import render, redirect
from django.contrib.auth import authenticate, login, logout
from django.contrib.auth.decorators import login_required
from django.contrib import messages
from django.contrib.auth.models import User
from .models import UserData
from .forms import RegisterForm
from .data import EXERCISES, FOODS, MOTIVATIONAL_QUOTES
from .utils import calculate_bmi, generate_training_plan, generate_nutrition_plan, update_streak
import random
import datetime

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
            height = form.cleaned_data['height']
            weight = form.cleaned_data['weight']
            age = form.cleaned_data['age']
            gender = form.cleaned_data['gender']
            goal = form.cleaned_data['goal']
            UserData.objects.create(
                user=user,
                height=height,
                weight=weight,
                age=age,
                gender=gender,
                goal=goal,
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
    try:
        user_data = UserData.objects.get(user=request.user)
    except UserData.DoesNotExist:
        messages.error(request, "Please complete your profile registration.")
        return redirect('register')  # Или новый view 'onboarding', если вы разделите

    # Остальной код (training_plan и т.д.)
    training_plan = generate_training_plan(user_data)
    nutrition_plan = generate_nutrition_plan(user_data)
    quote = random.choice(MOTIVATIONAL_QUOTES)
    streak = request.session.get('streak', user_data.streak)
    return render(request, 'fitcat/home.html', {
        'training_plan': training_plan,
        'nutrition_plan': nutrition_plan,
        'quote': quote,
        'streak': streak
    })
@login_required
def catalog(request):
    return render(request, 'fitcat/catalog.html')

@login_required
def exercises(request):
    return render(request, 'fitcat/exercises.html', {'exercises': EXERCISES})

@login_required
def exercise_detail(request, idx):
    if 0 <= idx < len(EXERCISES):
        ex = EXERCISES[idx]
        return render(request, 'fitcat/exercise_detail.html', {'ex': ex})
    return render(request, 'fitcat/404.html', status=404)

@login_required
def foods(request):
    return render(request, 'fitcat/foods.html', {'foods': FOODS})

@login_required
def profile(request):
    user_data = UserData.objects.get(user=request.user)
    bmi = calculate_bmi(user_data.height, user_data.weight)
    streak = request.session.get('streak', user_data.streak)
    return render(request, 'fitcat/profile.html', {'user_data': user_data, 'bmi': bmi, 'streak': streak})

def logout_view(request):
    logout(request)
    return redirect('signin')