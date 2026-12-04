#!/usr/bin/env bash
set -euo pipefail

ROOTFS_DIR="${1:-$HOME/eco-android/container/rootfs}"
MEM_LIMIT="${2:-256M}"

echo "[Eco-Android] Cargando módulos del kernel..."
sudo modprobe zram || true
sudo modprobe binder_linux || true

echo "[Eco-Android] Verificando nodos Binder IPC..."
ls -l /dev/*binder*

echo "[Eco-Android] Iniciando entorno aislado (MemoryMax=${MEM_LIMIT})..."
sudo systemd-run --scope -p "MemoryMax=${MEM_LIMIT}" \
  unshare --pid --fork --mount-proc \
  chroot "${ROOTFS_DIR}" /bin/sh -c "
    mount -t proc proc /proc 2>/dev/null || true
    mount -t sysfs sys /sys 2>/dev/null || true
    echo '=== Eco-Android RootFS Activo ==='
    uname -a
    free -m
    ps
  "
