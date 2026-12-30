#!/usr/bin/env bash
# Borra solo la VM de una persona y su disco. Conserva la imagen base para no descargarla otra vez.
set -euo pipefail
cd "$(dirname "$0")"
QUIEN=${1:-}
if ! [[ $QUIEN =~ ^[a-z][a-z0-9]{0,19}$ ]]; then
  echo "Uso: ./borrar-vm.sh nombre" >&2; exit 1
fi
VM=lab-$QUIEN
lv() { sudo virsh -c qemu:///system "$@"; }
lv destroy "$VM" >/dev/null 2>&1 || true
lv undefine "$VM" --nvram >/dev/null 2>&1 || lv undefine "$VM" >/dev/null 2>&1 || true
sudo rm -f "/var/lib/libvirt/images/$VM.qcow2" "/var/lib/libvirt/images/lab-base-$QUIEN.qcow2"
rm -rf ".lab/$QUIEN"
echo "VM $VM borrada."
