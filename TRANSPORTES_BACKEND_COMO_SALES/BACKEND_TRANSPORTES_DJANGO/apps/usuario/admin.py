from django.contrib import admin
from apps.usuario.models import Usuario


@admin.register(Usuario)
class UsuarioAdmin(admin.ModelAdmin):
    list_display = ('id', 'nombre', 'email', 'rol', 'es_principal', 'activo')
    search_fields = ('nombre', 'email')
    list_filter = ('rol', 'activo')
