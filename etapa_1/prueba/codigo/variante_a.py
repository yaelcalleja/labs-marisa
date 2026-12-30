

@login_required
def renombrar(request, doc_id):
    doc = Documento.objects.get(pk=doc_id)
    if request.method == "POST":
        doc.titulo = request.POST["titulo"]
        doc.save()
        return redirect("lista")
    return render(request, "renombrar.html", {"doc": doc})
