#!/usr/bin/env bash
# Crea los archivos del taller. Se ejecuta DENTRO del servidor de práctica, nunca en otro equipo.
set -eu
if [ "$(hostname)" != servidor-practica ]; then
  echo "Este equipo no es el servidor de práctica. No se cambió nada." >&2; exit 1
fi
umask 022
T=/srv/taller
rm -rf "$T"
getent group taller >/dev/null || groupadd taller
usermod -aG taller lab
mkdir -p "$T"/{registros,scripts,compartido} "$T"/archivo/2025/{enero,junio,noviembre}/copias

cat > "$T/LEEME.txt" <<'EOF'
Bienvenido al taller.

registros/   lo que la app fue anotando
scripts/     programas pequeños
compartido/  documentos del grupo taller
archivo/     cosas viejas, un poco desordenadas

Puedes romper lo que quieras: esta máquina se vuelve a crear en minutos.
EOF

: > "$T/registros/app.log"
for i in $(seq 1 240); do
  nivel=INFO; texto="solicitud atendida"
  case $i in
    17|58|59|103|144|201|233) nivel=ERROR; texto="no se pudo guardar el documento" ;;
    40|90|180) nivel=AVISO; texto="respuesta lenta" ;;
  esac
  printf '2027-01-04 %02d:%02d:00 %s %s\n' $((8 + i / 60)) $((i % 60)) "$nivel" "$texto" >> "$T/registros/app.log"
done

echo "respaldo viejo" > "$T/archivo/2025/enero/copias/respaldo.txt"
echo "respaldo viejo" > "$T/archivo/2025/noviembre/copias/respaldo-2.txt"
echo "La palabra es: brujula" > "$T/archivo/2025/junio/copias/respaldo-final.txt"

cat > "$T/scripts/saludo.sh" <<'EOF'
#!/bin/sh
echo "Hola, $(whoami). La palabra es: martillo"
EOF
chown lab:lab "$T/scripts/saludo.sh"
chmod 644 "$T/scripts/saludo.sh"

echo "Reporte del taller. La palabra es: escalera" > "$T/compartido/reporte.txt"
chown root:root "$T/compartido/reporte.txt"
chmod 640 "$T/compartido/reporte.txt"
echo "Archivos del laboratorio listos."
