#!/usr/bin/env bash
# Arranque del contenedor. La primera vez crea el usuario, su contraseña y los archivos.
set -eu
if ! id lab >/dev/null 2>&1; then
  useradd -m -s /bin/bash -G sudo lab
  clave=$(head -c 5 /dev/urandom | od -An -tx1 | tr -d ' \n')
  echo "lab:$clave" | chpasswd
  /opt/taller/preparar.sh
  printf '\n  Usuario:     lab\n  Contraseña:  %s\n\n' "$clave" > /root/acceso.txt
fi
ssh-keygen -A >/dev/null
mkdir -p /run/sshd
nginx
cat /root/acceso.txt
exec /usr/sbin/sshd -D
