from django.db import models
from django.contrib.auth.models import User

class UserData(models.Model):
    user = models.OneToOneField(User, on_delete=models.CASCADE)
    height = models.FloatField()
    weight = models.FloatField()
    age = models.IntegerField()
    gender = models.CharField(max_length=10, choices=[('Мужской', 'Мужской'), ('Женский', 'Женский')])
    goal = models.CharField(max_length=20, choices=[('Похудеть', 'Похудеть'), ('Набрать мышцы', 'Набрать мышцы'), ('Поддерживать форму', 'Поддерживать форму')])
    streak = models.IntegerField(default=1)
    last_active = models.DateField(null=True)

    def __str__(self):
        return f"Data for {self.user.username}"
