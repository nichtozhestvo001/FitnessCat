from django.contrib import admin
from .models import UserData, Food, Exercise, NutritionTask, TrainingTask

admin.site.register(UserData)
admin.site.register(Food)
admin.site.register(Exercise)
admin.site.register(NutritionTask)
admin.site.register(TrainingTask)

