# Eco-Android

Entorno ligero basado en GNU/Linux (Debian) diseñado para ejecutar aplicaciones y entorno gráfico de Android (LineageOS / Waydroid) sobre hardware de bajos recursos mediante contenedores LXC y comunicación IPC nativa del kernel.

## Arquitectura del Sistema

- **Sistema Base:** Debian GNU/Linux (Kernel 6.12+) con gestión optimizada de memoria (`zRAM`).
- **Aislamiento y Contenedores:** LXC (`waydroid-container`) compartiendo el kernel anfitrión sin sobrecarga de emulación completa.
- **Comunicación entre Procesos (IPC):** Módulos nativos del kernel Linux (`binder_linux`) exponiendo `/dev/binder`, `/dev/hwbinder` y `/dev/vndbinder`.
- **Servidor Gráfico y Compositor:** Protocolo Wayland ejecutado sobre **Cage** (compositor minimalista *single-window* tipo kiosk) en sustitución de Weston para reducir el consumo de RAM/CPU y resolver conflictos del protocolo `xdg_wm_base`.
- **Renderizado Gráfico:** Soporte para aceleración por hardware (`Mesa`/`DRM`) en equipos físicos compatibles y respaldo por software (`SwiftShader` + `pixman`) para entornos virtualizados sin GPU dedicada.

## Fases Desarrolladas

1. **Fase 1 – Preparación del Entorno Base:** Instalación minimalista de Debian, configuración de acceso remoto SSH y optimización de memoria con `zRAM`.
2. **Fase 2 – Soporte de Kernel e IPC:** Habilitación de los nodos de comunicación `binder`, `hwbinder` y `vndbinder` requeridos por el framework de Android.
3. **Fase 3 – Despliegue de Waydroid:** Inicialización de imágenes `VANILLA` / `MAINLINE` y configuración del contenedor LXC.
4. **Fase 4 – Interfaz Gráfica y Optimización de Recursos:** Migración del compositor gráfico de Weston a **Cage**, desactivación de animaciones del sistema y validación de estabilidad en entorno con 2 vCPUs.

## Ejecución Rápida

```bash
# Iniciar el contenedor base
sudo systemctl start waydroid-container

# Lanzar el entorno gráfico completo de Android en Cage
WLR_RENDERER=pixman cage -s -- waydroid show-full-ui
```
