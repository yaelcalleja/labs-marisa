#!/usr/bin/env bash
# Revisa el taller. Se ejecuta DENTRO del servidor de práctica y no cambia nada.
# shellcheck disable=SC2016,SC2034  # las variables se usan dentro de eval
set -u
[ "$(hostname)" = servidor-practica ] || { echo "Este equipo no es el servidor de práctica." >&2; exit 1; }
[ "$(id -u)" = 0 ] || { echo "Ejecútalo con sudo." >&2; exit 1; }
faltan=0
marca() {
  if eval "$2" >/dev/null 2>&1; then echo "[ok]    $1"; else echo "[falta] $1"; faltan=$((faltan + 1)); fi
}
h=/home/lab/taller; r=/srv/taller/compartido/reporte.txt; s=/srv/taller/scripts/saludo.sh
modo() { stat -c %a "$1"; }
marca "Paso 4: existe la copia de LEEME.txt"      'cmp $h/copias/LEEME.txt /srv/taller/LEEME.txt'
marca "Paso 4: existe notas/privado.txt"          '[ -s $h/notas/privado.txt ]'
marca "Paso 4: solo tú puedes leer la nota"       '[ "$(modo $h/notas/privado.txt)" = 600 ]'
marca "Paso 5: puedes ejecutar saludo.sh"         'runuser -u lab -- $s'
marca "Paso 5: solo el dueño puede modificarlo"   '[ "$(modo $s)" = 755 ]'
marca "Paso 6: puedes leer reporte.txt"           'runuser -u lab -- cat $r'
marca "Paso 6: los demás no pueden leerlo"        '! runuser -u nobody -- cat $r'
marca "Paso 6: puedes leerlo, pero no cambiarlo"  '! runuser -u lab -- test -w $r'
echo
if [ "$faltan" = 0 ]; then echo "Completo."; else echo "Faltan $faltan."; fi
