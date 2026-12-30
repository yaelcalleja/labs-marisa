# Ejercicio 2: una solución correcta para documentos/views.py
from django.contrib.auth.decorators import login_required
from django.db.models import F
from django.http import FileResponse
from django.shortcuts import get_object_or_404, render

from .models import Documento


@login_required
def lista(request):
    documentos = Documento.objects.filter(propietario=request.user)
    return render(request, "lista.html", {"documentos": documentos})


@login_required
def descargar(request, doc_id):
    # Un documento ajeno responde igual que uno inexistente: 404.
    doc = get_object_or_404(Documento, pk=doc_id, propietario=request.user)
    # La suma la hace la base de datos, sin condición de carrera.
    Documento.objects.filter(pk=doc.pk).update(descargas=F("descargas") + 1)
    return FileResponse(doc.archivo.open("rb"))
