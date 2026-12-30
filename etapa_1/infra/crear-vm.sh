#!/usr/bin/env bash
# Crea el servidor de práctica de una persona, prepara el taller y muestra los datos de acceso.
# Córrelo en tu PC, no en el servidor de producción.
#
#   ./crear-vm.sh xavier                      crea la VM lab-xavier; descarga Debian 13 la primera vez
#   IMAGEN=/ruta/imagen.qcow2 ./crear-vm.sh xavier   usa una imagen cloud que ya tengas
set -euo pipefail
cd "$(dirname "$0")"
export LC_ALL=C
lv() { sudo virsh -c qemu:///system "$@"; }

QUIEN=${1:-}
if ! [[ $QUIEN =~ ^[a-z][a-z0-9]{0,19}$ ]]; then
  echo "Uso: ./crear-vm.sh nombre   (minúsculas y números, sin espacios)" >&2; exit 1
fi
VM=lab-$QUIEN
LAB=.lab/$QUIEN
ALMACEN=/var/lib/libvirt/images
DISCO="$ALMACEN/$VM.qcow2"
BASE="$ALMACEN/lab-base-debian13-generic.qcow2"
ORIGEN=https://cloud.debian.org/images/cloud/trixie/latest
# "generic" y no "genericcloud": esa no trae el driver del CD donde va la configuración de cloud-init.
ARCHIVO=debian-13-generic-amd64.qcow2

for programa in sudo virsh virt-install qemu-img openssl ssh-keygen curl xorrisofs; do
  type -P "$programa" >/dev/null || { echo "Falta instalar: $programa" >&2; exit 1; }
done
if lv dominfo "$VM" >/dev/null 2>&1; then
  echo "La VM $VM ya existe. Bórrala primero con ./borrar-vm.sh $QUIEN" >&2; exit 1
fi
if ! lv net-list --name | grep -qx default; then
  echo "La red 'default' de libvirt está apagada. Actívala con:" >&2
  echo "  sudo virsh net-start default" >&2; exit 1
fi

umask 077
mkdir -p "$LAB"

# 1. Imagen base
if [ -n "${IMAGEN:-}" ]; then
  BASE="$ALMACEN/lab-base-$QUIEN.qcow2"
  sudo cp "$IMAGEN" "$BASE"
elif ! sudo test -f "$BASE"; then
  echo "Descargando Debian 13..."
  curl -fL --progress-bar -o ".lab/$ARCHIVO" "$ORIGEN/$ARCHIVO"
  curl -fsSL "$ORIGEN/SHA512SUMS" | grep " $ARCHIVO\$" > .lab/SHA512SUMS
  (cd .lab && sha512sum -c SHA512SUMS)
  sudo mv ".lab/$ARCHIVO" "$BASE"
fi
sudo chmod 644 "$BASE"
FORMATO=$(sudo qemu-img info "$BASE" | awk '/^file format:/ {print $3}')

# 2. Accesos: contraseña para quien practica y llave para ti
CLAVE=$(openssl rand -hex 5)
HASH=$(printf '%s' "$CLAVE" | openssl passwd -6 -stdin)
[ -f .lab/instructor ] || ssh-keygen -q -t ed25519 -N '' -C instructor -f .lab/instructor

cat > "$LAB/user-data" <<EOF
#cloud-config
hostname: servidor-practica
ssh_pwauth: true
users:
  - name: instructor
    shell: /bin/bash
    lock_passwd: true
    sudo: "ALL=(ALL) NOPASSWD:ALL"
    ssh_authorized_keys:
      - "$(cat .lab/instructor.pub)"
  - name: lab
    shell: /bin/bash
    lock_passwd: false
    passwd: "$HASH"
    sudo: "ALL=(ALL) ALL"
package_update: true
packages:
  - nginx
  - curl
  - man-db
EOF

# 3. VM
# --video vga: el GRUB de Debian 13 se reinicia sin cargar el kernel si no hay tarjeta de video.
sudo qemu-img create -q -f qcow2 -F "$FORMATO" -b "$BASE" "$DISCO" 10G
sudo virt-install --connect qemu:///system --name "$VM" --memory 1024 --vcpus 1 --import \
  --osinfo detect=on,require=off \
  --disk "path=$DISCO,format=qcow2,bus=virtio" \
  --network network=default,model=virtio \
  --cloud-init "user-data=$LAB/user-data" \
  --graphics none --video vga --noautoconsole

echo "Esperando la IP..."
IP=
for _ in $(seq 60); do
  IP=$(lv domifaddr "$VM" 2>/dev/null | awk '/ipv4/ {split($4, a, "/"); print a[1]; exit}')
  [ -n "$IP" ] && break
  sleep 3
done
[ -n "$IP" ] || { echo "La VM no recibió IP. Revisa con: sudo virsh console $VM" >&2; exit 1; }
echo "$IP" > "$LAB/ip"

entrar() {
  ssh -i .lab/instructor -o IdentitiesOnly=yes -o StrictHostKeyChecking=no \
    -o UserKnownHostsFile=/dev/null -o LogLevel=ERROR -o ConnectTimeout=5 "instructor@$IP" "$@"
}
echo "Esperando a que cloud-init termine (instala nginx)..."
LISTA=
for _ in $(seq 60); do entrar true 2>/dev/null && { LISTA=1; break; }; sleep 3; done
if [ -z "$LISTA" ]; then
  echo "La VM tiene IP ($IP), pero no acepta la llave: cloud-init no aplicó la configuración." >&2
  echo "Mira el arranque con: sudo virsh console $VM   (se sale con Ctrl+])" >&2
  echo "Si usaste IMAGEN=, debe ser una imagen 'generic', no 'genericcloud'." >&2
  exit 1
fi
entrar 'cloud-init status --wait' >/dev/null || true
if ! entrar 'curl -fsS -o /dev/null http://localhost'; then
  echo "nginx no quedó instalado. Casi siempre es que la VM no tiene internet." >&2
  echo "Si tienes Docker en este equipo, revisa que su firewall no bloquee la red de libvirt." >&2
  exit 1
fi

# 4. Archivos del laboratorio
entrar 'sudo bash -s' < ../conjunto/repositorio-practica/taller/preparar.sh

cat <<EOF | tee "$LAB/acceso.txt"

VM lista. Datos para entrar:

  Servidor:    $IP
  Usuario:     lab
  Contraseña:  $CLAVE
EOF
echo
echo "Quedaron guardados en infra/$LAB/acceso.txt"
