#!/usr/bin/env bash
# Agrega a una copia de practica-firmas la función nueva que se corrige en la prueba.
#
#   ./preparar.sh a /ruta/practica-firmas    "renombrar": deja cambiar el título de un documento ajeno
#   ./preparar.sh b /ruta/practica-firmas    "ficha": deja ver y borrar un documento ajeno
#
# Usa "a" la primera vez y "b" si hay que repetir la prueba.
set -euo pipefail
AQUI=$(cd "$(dirname "$0")" && pwd)
REPO=${2:-}
case "${1:-}" in
  a) V=renombrar ;;
  b) V=ficha ;;
  *) sed -n '2,7p' "$0" | sed 's/^# \{0,1\}//'; exit 1 ;;
esac
[ -f "$REPO/documentos/views.py" ] || { echo "No encuentro documentos/views.py en '$REPO'." >&2; exit 1; }
if grep -q "def $V(" "$REPO/documentos/views.py"; then echo "Esa variante ya está puesta." >&2; exit 1; fi
cat "$AQUI/variante_$1.py" >> "$REPO/documentos/views.py"
python3 - "$REPO" "$V" <<'PY'
import pathlib, re, sys
repo, v = pathlib.Path(sys.argv[1]), sys.argv[2]
vistas = repo / "documentos/views.py"
t = vistas.read_text()
if not re.search(r"^from django\.shortcuts import .*\bredirect\b", t, re.M):
    t, n = re.subn(r"^(from django\.shortcuts import )([\w, ]+)$",
                   lambda m: m[1] + ", ".join(sorted({*m[2].split(", "), "redirect"})), t, count=1, flags=re.M)
    if not n:
        t = "from django.shortcuts import redirect\n" + t
vistas.write_text(t)
urls = repo / "config/urls.py"
t = urls.read_text()
t, n = re.subn(r'^(    path\("entrar/")', f'    path("documentos/<int:doc_id>/{v}/", views.{v}, name="{v}"),\n\\1', t, count=1, flags=re.M)
assert n, "no encontré dónde agregar la URL"
urls.write_text(t)
lista = repo / "templates/lista.html"
t = lista.read_text()
nuevo = t.replace(" descargas)</li>", f" descargas) <a href=\"{{% url '{v}' doc.pk %}}\">{v}</a></li>", 1)
assert nuevo != t, "no encontré la lista de documentos"
lista.write_text(nuevo)
PY
cp "$AQUI/$V.html" "$REPO/templates/$V.html"
echo "Lista la variante '$V'. Revísala con git diff, súbela a main y da acceso."
