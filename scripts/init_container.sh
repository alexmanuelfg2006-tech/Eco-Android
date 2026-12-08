#!/usr/bin/env bash
set -euo pipefail

ROOTFS_DIR="${1:-$HOME/eco-android/container/rootfs}"
MEM_LIMIT="${2:-256M}"

echo "[Eco-Android] Cargando modulos del kernel..."
sudo modprobe zram || true
sudo modprobe binder_linux || true

echo "[Eco-Android] Preparando nodos de dispositivo en rootfs..."
sudo mkdir -p "${ROOTFS_DIR}/dev" "${ROOTFS_DIR}/proc" "${ROOTFS_DIR}/sys"
sudo touch "${ROOTFS_DIR}/dev/binder"
mountpoint -q "${ROOTFS_DIR}/dev/binder" || sudo mount --bind /dev/binder "${ROOTFS_DIR}/dev/binder"

cleanup() {
  sudo umount "${ROOTFS_DIR}/dev/binder" 2>/dev/null || true
}
trap cleanup EXIT

echo "[Eco-Android] Iniciando entorno Android minimo (MemoryMax=${MEM_LIMIT})..."
sudo systemd-run --scope -p "MemoryMax=${MEM_LIMIT}" \
  unshare --pid --fork --mount-proc \
  env -i HOME=/data PATH=/system/bin:/bin ANDROID_ROOT=/system ANDROID_DATA=/data TERM="${TERM:-xterm}" \
  /usr/sbin/chroot "${ROOTFS_DIR}" /bin/sh -c "
    mount -t proc proc /proc 2>/dev/null || true
    mount -t sysfs sys /sys 2>/dev/null || true
    echo '=== Eco-Android UserSpace Activo ==='
    echo "ANDROID_ROOT=\$ANDROID_ROOT" && echo "ANDROID_DATA=\$ANDROID_DATA"
    ls -l /dev/binder
    cat /system/build.prop
    toybox --version
  "
