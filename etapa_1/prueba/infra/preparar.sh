#!/usr/bin/env bash
# Crea la prueba de la etapa 1 con datos al azar. Se ejecuta DENTRO del servidor de práctica.
# Cada vez que se ejecuta borra la prueba anterior y crea una distinta.
set -eu
[ "$(hostname)" = servidor-practica ] || { echo "Este equipo no es el servidor de práctica." >&2; exit 1; }
[ "$(id -u)" = 0 ] || { echo "Ejecútalo como root." >&2; exit 1; }
umask 022
uno() { shuf -n 1 -e "$@"; }
P=/srv/prueba
R=/home/lab/respuestas.txt
rm -rf "$P" "$R"
getent group auditoria >/dev/null || groupadd auditoria
usermod -aG auditoria lab

errores=$(shuf -i 6-14 -n 1)
palabra=$(uno cometa farol canela puente tortuga violin)
sala=$(uno norte sur oriente poniente)
mkdir -p "$P"/{registros,herramientas,informes} "$P"/bodega/{norte,sur,oriente,poniente}/{2024,2025}

# Registro: los errores caen en minutos al azar.
total=300
marcados=" $(shuf -i 5-$((total - 5)) -n "$errores" | tr '\n' ' ') "
ultimo=
for i in $(seq 1 $total); do
  hora=$(printf '%02d:%02d' $((7 + i / 60)) $((i % 60)))
  nivel=INFO; texto="solicitud atendida"
  if [[ $marcados == *" $i "* ]]; then nivel=ERROR; texto="no se pudo leer el archivo"; ultimo=$hora
  elif [ $((i % 70)) = 0 ]; then nivel=AVISO; texto="respuesta lenta"; fi
  echo "2027-01-11 $hora:00 $nivel $texto"
done > "$P/registros/servicio.log"

for d in "$P"/bodega/*/*; do echo "nada por aquí" > "$d/nota.txt"; done
echo "$palabra" > "$P/bodega/$sala/$(uno 2024 2025)/hallazgo.txt"

printf '#!/bin/sh\necho "Herramienta lista"\n' > "$P/herramientas/estado.sh"
chown lab:lab "$P/herramientas/estado.sh"; chmod 644 "$P/herramientas/estado.sh"

echo "Informe interno" > "$P/informes/mensual.txt"
chown root:root "$P/informes/mensual.txt"; chmod 640 "$P/informes/mensual.txt"

cat > "$R" <<'TXT'
errores:
hora del último error:
palabra:
TXT
chown lab:lab "$R"
printf '%s\n%s\n%s\n' "$errores" "$ultimo" "$palabra" > /root/prueba-etapa-1
chmod 600 /root/prueba-etapa-1
echo "Prueba lista: /srv/prueba. Las respuestas van en $R"
echo "Si la persona ya había entrado, que salga y vuelva a entrar para que tome su grupo nuevo."
