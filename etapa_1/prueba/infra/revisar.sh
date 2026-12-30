#!/usr/bin/env bash
# Revisa la prueba de la etapa 1. Se ejecuta DENTRO del servidor de práctica y no cambia nada.
# shellcheck disable=SC2016,SC2034  # las variables se usan dentro de eval
set -u
[ "$(hostname)" = servidor-practica ] || { echo "Este equipo no es el servidor de práctica." >&2; exit 1; }
[ -r /root/prueba-etapa-1 ] || { echo "No hay una prueba preparada." >&2; exit 1; }
{ read -r errores; read -r ultimo; read -r palabra; } < /root/prueba-etapa-1
puntos=0
marca() {
  if eval "$2" >/dev/null 2>&1; then echo "[ok]    $1"; puntos=$((puntos + 1)); else echo "[falta] $1"; fi
}
R=/home/lab/respuestas.txt; e=/srv/prueba/herramientas/estado.sh; m=/srv/prueba/informes/mensual.txt
dato() { grep -i "^$1:" "$R" | cut -d: -f2- | tr -d ' \r'; }
hora=$(dato "hora del último error")
marca "Errores: $errores (contestó: $(dato errores))"          '[ "$(dato errores)" = "$errores" ]'
marca "Último error: $ultimo (contestó: $hora)"                '[ "${hora:0:5}" = "$ultimo" ]'
marca "Palabra: $palabra (contestó: $(dato palabra))"          '[ "$(dato palabra | tr A-Z a-z)" = "$palabra" ]'
marca "respuestas.txt solo lo lee y cambia su dueño (600)"     '[ "$(stat -c %a $R)" = 600 ]'
marca "Todos ejecutan estado.sh y solo el dueño lo cambia"     'runuser -u lab -- $e && [ "$(stat -c %a $e)" = 755 ]'
marca "lab lee mensual.txt sin sudo y no puede cambiarlo"      'runuser -u lab -- cat $m && ! runuser -u lab -- test -w $m'
marca "Los demás siguen sin poder leer mensual.txt"            '! runuser -u nobody -- cat $m && runuser -u lab -- cat $m'
echo
echo "Aciertos: $puntos de 7. Pasa con los 7; los permisos no se aprueban a medias."
