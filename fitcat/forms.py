from django import forms
from django.contrib.auth.forms import UserCreationForm
from django.contrib.auth.models import User
from django.core.exceptions import ValidationError

from .models import UserData


class RegisterForm(UserCreationForm):
    email = forms.EmailField(required=True)
    height = forms.FloatField(required=True, label='Рост (см)')
    weight = forms.FloatField(required=True, label='Вес (кг)')
    age = forms.IntegerField(required=True, label='Возраст')
    gender = forms.ChoiceField(choices=[('Мужской', 'Мужской'), ('Женский', 'Женский')], label='Пол')
    goal = forms.ChoiceField(choices=[('Похудеть', 'Похудеть'), ('Набрать мышцы', 'Набрать мышцы'), ('Поддерживать форму', 'Поддерживать форму')], label='Цель')

    class Meta:
        model = User
        fields = ('email', 'password1', 'password2', 'height', 'weight', 'age', 'gender', 'goal')

    def clean_email(self):
        email = self.cleaned_data.get('email').lower()
        if User.objects.filter(username=email).exists():
            raise ValidationError("Пользователь с таким email уже существует.")
        return email


class AvatarForm(forms.ModelForm):
    class Meta:
        model = UserData
        fields = ["avatar"]
