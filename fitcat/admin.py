from django.contrib import admin
from .models import UserData, Food, Exercise, NutritionTask, TrainingTask


@admin.register(UserData)
class UserDataAdmin(admin.ModelAdmin):
    list_display = ("user", "goal", "height", "weight", "age", "gender", "streak")
    search_fields = ("user__username", "user__email")
    list_filter = ("goal", "gender")


admin.site.register(Food)
admin.site.register(Exercise)
admin.site.register(NutritionTask)
admin.site.register(TrainingTask)
