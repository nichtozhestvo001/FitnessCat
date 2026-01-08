from django.urls import path
from . import views

urlpatterns = [
    path('', views.signin, name='signin'),
    path('register/', views.register, name='register'),
    path('home/', views.home, name='home'),
    path('catalog/', views.catalog, name='catalog'),
    path('exercises/', views.exercises, name='exercises'),
    path('exercise/<int:idx>/', views.exercise_detail, name='exercise_detail'),
    path('foods/', views.foods, name='foods'),
    path('profile/', views.profile, name='profile'),
    path('logout/', views.logout_view, name='logout'),
]