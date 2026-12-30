#!/usr/bin/env bash
# Revisa la rama entregada en la prueba de código. Trabaja sobre una copia; no cambia el repositorio.
#
#   ./revisar.sh /ruta/practica-firmas nombre-de-la-rama
set -euo pipefail
AQUI=$(cd "$(dirname "$0")" && pwd)
[ $# = 2 ] || { sed -n '4p' "$0" | sed 's/^# *//'; exit 1; }
REPO=$1; RAMA=$2
T=$(mktemp -d); trap 'rm -rf "$T"' EXIT
git -C "$REPO" archive "$RAMA" | tar -x -C "$T"
PY=${PYTHON:-python3}
"$PY" -m venv "$T/.venv" 2>/dev/null
"$T/.venv/bin/pip" install -q --disable-pip-version-check -r "$T/requirements.txt"
cd "$T"
export SECRET_KEY=solo-para-revisar DEBUG=1 ALLOWED_HOSTS=localhost,testserver
echo "== Sus pruebas, con su corrección"
.venv/bin/python manage.py test documentos 2>&1 | tail -n 4
echo
echo "== La entrega"
cp "$AQUI/prueba_oculta.py" documentos/test_entrega.py
.venv/bin/python manage.py test documentos.test_entrega -v 2 2>&1 | grep -E '^test_|^(Ran|OK|FAILED)' || true
rm documentos/test_entrega.py
echo
echo "== ¿Sus pruebas detectan la falla? Se pone otra vez la vista original"
.venv/bin/python - "$AQUI" <<'PY'
import pathlib, re, sys
p = pathlib.Path("documentos/views.py")
t = p.read_text()
letra, v = ("a", "renombrar") if "def renombrar(" in t else ("b", "ficha")
original = pathlib.Path(sys.argv[1], f"variante_{letra}.py").read_text().strip()
t = re.sub(rf"(?:^@[^\n]*\n)*^def {v}\(.*?(?=^\S|\Z)", "", t, flags=re.M | re.S)
p.write_text(t.rstrip() + "\n\n\n" + original + "\n")
if not re.search(r"import .*\bredirect\b", t):
    p.write_text("from django.shortcuts import redirect\n" + p.read_text())
PY
if ! .venv/bin/python manage.py check >/dev/null 2>&1; then
  echo "No pude hacer esta comprobación. Revísala a mano."
elif .venv/bin/python manage.py test documentos >/dev/null 2>&1; then
  echo "[falta] Sus pruebas pasan aunque la falla siga ahí."
else
  echo "[ok]    Al menos una de sus pruebas falla con la vista original."
fi
