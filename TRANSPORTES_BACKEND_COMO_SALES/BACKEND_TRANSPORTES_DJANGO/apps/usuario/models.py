from django.db import models
from django.contrib.auth.hashers import make_password, check_password


class Usuario(models.Model):
    ROLES = [
        ('admin', 'Administrador'),
        ('operador', 'Operador'),
        ('cliente', 'Cliente'),
    ]

    nombre = models.CharField(max_length=120)
    email = models.EmailField(unique=True)
    password = models.CharField(max_length=200)
    rol = models.CharField(max_length=20, choices=ROLES, default='operador')
    es_principal = models.BooleanField(default=False)
    activo = models.BooleanField(default=True)
    creado_en = models.DateTimeField(auto_now_add=True)

    @property
    def is_authenticated(self):
        return True

    @property
    def is_anonymous(self):
        return False

    def set_password(self, raw_password):
        self.password = make_password(raw_password)

    def check_password(self, raw_password):
        return check_password(raw_password, self.password)

    def save(self, *args, **kwargs):
        if self.password and not self.password.startswith(('pbkdf2_', 'argon2$', 'bcrypt')):
            self.password = make_password(self.password)
        super().save(*args, **kwargs)

    def __str__(self):
        return f'{self.nombre} ({self.email})'