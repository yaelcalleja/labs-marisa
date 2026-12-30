#!/usr/bin/env bash
# Ejecuta un script dentro del servidor de práctica de una persona.
#
#   ./en-servidor.sh xavier taller             revisa el taller
#   ./en-servidor.sh xavier preparar-prueba    crea una prueba nueva, con otros datos
#   ./en-servidor.sh xavier revisar-prueba     la revisa
#
# Usa "contenedor" en lugar del nombre si practica con Docker en este mismo equipo.
set -euo pipefail
cd "$(dirname "$0")"
QUIEN=${1:-}
case "${2:-}" in
  taller)          GUION=conjunto/repositorio-practica/taller/revisar.sh ;;
  preparar-prueba) GUION=prueba/infra/preparar.sh ;;
  revisar-prueba)  GUION=prueba/infra/revisar.sh ;;
  *) sed -n '2,8p' "$0" | sed 's/^# \{0,1\}//'; exit 1 ;;
esac
if [ "$QUIEN" = contenedor ]; then
  docker exec -i taller bash -s < "$GUION"
else
  [ -f "infra/.lab/$QUIEN/ip" ] || { echo "No hay VM para '$QUIEN'. Créala con infra/crear-vm.sh" >&2; exit 1; }
  ssh -i infra/.lab/instructor -o IdentitiesOnly=yes -o StrictHostKeyChecking=no \
    -o UserKnownHostsFile=/dev/null -o LogLevel=ERROR "instructor@$(cat "infra/.lab/$QUIEN/ip")" 'sudo bash -s' < "$GUION"
fi
