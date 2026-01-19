from django.db import models
from django.contrib.auth.models import User


class UserData(models.Model):
    user = models.OneToOneField(User, on_delete=models.CASCADE)
    height = models.FloatField()
    weight = models.FloatField()
    age = models.IntegerField()
    gender = models.CharField(max_length=10, choices=[('Мужской', 'Мужской'), ('Женский', 'Женский')])
    goal = models.CharField(
        max_length=20,
        choices=[('Похудеть', 'Похудеть'), ('Набрать мышцы', 'Набрать мышцы'), ('Поддерживать форму', 'Поддерживать форму')]
    )

    avatar = models.ImageField(
        upload_to='avatars/',
        blank=True,
        null=True,
        default='avatars/default.png'
    )

    streak = models.IntegerField(default=1)
    last_active = models.DateField(null=True)

    def __str__(self):
        return f"Data for {self.user.username}"


class Exercise(models.Model):
    name = models.CharField(max_length=100)
    image_url = models.URLField(blank=True)
    description = models.TextField(blank=True)
    instructions = models.JSONField(blank=True, default=list)
    level = models.CharField(max_length=20, blank=True)
    calories = models.IntegerField(default=0)
    type = models.CharField(max_length=20, blank=True)

    def __str__(self):
        return self.name


class Food(models.Model):
    name = models.CharField(max_length=100)
    calories = models.IntegerField(default=0)
    image_url = models.URLField(blank=True)

    def __str__(self):
        return self.name


class TrainingTask(models.Model):
    user = models.ForeignKey(User, on_delete=models.CASCADE)
    exercise = models.ForeignKey(Exercise, on_delete=models.CASCADE)
    date = models.DateField()
    completed = models.BooleanField(default=False)

    class Meta:
        unique_together = ("user", "date", "exercise")

    def __str__(self):
        return f"{self.user.username} - {self.exercise.name} ({self.date})"


class NutritionTask(models.Model):
    MEAL_BREAKFAST = "breakfast"
    MEAL_LUNCH = "lunch"
    MEAL_DINNER = "dinner"

    MEAL_CHOICES = [
        (MEAL_BREAKFAST, "Завтрак"),
        (MEAL_LUNCH, "Обед"),
        (MEAL_DINNER, "Ужин"),
    ]

    user = models.ForeignKey(User, on_delete=models.CASCADE)
    food = models.ForeignKey(Food, on_delete=models.CASCADE)
    date = models.DateField()
    meal_type = models.CharField(
        max_length=20,
        choices=MEAL_CHOICES,
        default=MEAL_LUNCH,
        db_index=True,
    )
    completed = models.BooleanField(default=False)

    class Meta:
        unique_together = ("user", "date", "food")

    def __str__(self):
        return f"{self.user.username} - {self.food.name} [{self.meal_type}] ({self.date})"

class DayPlanSeed(models.Model):
        user = models.ForeignKey(User, on_delete=models.CASCADE)
        date = models.DateField(db_index=True)
        seed = models.CharField(max_length=64, default="0")

        class Meta:
            unique_together = ("user", "date")

        def __str__(self):
            return f"{self.user.username} {self.date} seed={self.seed}"
