

@login_required
def ficha(request, doc_id):
    doc = Documento.objects.get(pk=doc_id)
    if request.method == "POST":
        doc.delete()
        return redirect("lista")
    return render(request, "ficha.html", {"doc": doc})
