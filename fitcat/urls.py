from django.urls import path
from . import views

urlpatterns = [
    path('', views.signin, name='signin'),
    path('register/', views.register, name='register'),

    path('home/', views.home, name='home'),
    path('catalog/', views.catalog, name='catalog'),

    path('exercises/', views.exercises, name='exercises'),
    path('exercise/<int:pk>/', views.exercise_detail, name='exercise_detail'),
    path('foods/', views.foods, name='foods'),

    path('plan/edit/', views.edit_plan, name='edit_plan'),

    path('plan/add-food/<int:food_id>/', views.add_food_to_day, name='add_food_to_day'),
    path('plan/add-exercise/<int:exercise_id>/', views.add_exercise_to_day, name='add_exercise_to_day'),

    path('plan/toggle-food/<int:task_id>/', views.toggle_nutrition_task, name='toggle_nutrition_task'),
    path('plan/toggle-ex/<int:task_id>/', views.toggle_training_task, name='toggle_training_task'),

    path('plan/delete-food/<int:task_id>/', views.delete_nutrition_task, name='delete_nutrition_task'),
    path('plan/delete-ex/<int:task_id>/', views.delete_training_task, name='delete_training_task'),

    path('plan/move-food/<int:task_id>/', views.move_nutrition_task, name='move_nutrition_task'),

    path('profile/', views.profile, name='profile'),
    path('logout/', views.logout_view, name='logout'),

]
