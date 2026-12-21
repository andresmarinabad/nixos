#!/usr/bin/env bash
# Configura e instala las aplicaciones Flatpak del usuario.
# Se puede ejecutar de forma independiente, sin reconstruir NixOS.
set -euo pipefail

ANYCUBIC_APP_ID="io.github.minetech13.AnycubicSlicer"
ANYCUBIC_REMOTE_NAME="anycubic-slicer"
ANYCUBIC_REMOTE_URL="https://minetech13.github.io/anycubic-slicer-next/anycubic-slicer.flatpakrepo"

info() { echo "  [✓] $*"; }
die() { echo "  [✗] $*" >&2; exit 1; }

command -v flatpak >/dev/null 2>&1 || die "Flatpak no está instalado."

echo "Configurando aplicaciones Flatpak..."

# Repositorio general de aplicaciones.
flatpak remote-add --user --if-not-exists flathub \
  https://flathub.org/repo/flathub.flatpakrepo

# Retira Bambu Studio, que ya no se utiliza.
if flatpak info --user com.bambulab.BambuStudio >/dev/null 2>&1; then
  flatpak uninstall --user --noninteractive com.bambulab.BambuStudio
  info "Bambu Studio desinstalado."
fi

# Repositorio e instalación de Anycubic Slicer Next.
flatpak remote-add --user --if-not-exists "$ANYCUBIC_REMOTE_NAME" "$ANYCUBIC_REMOTE_URL"

if flatpak info --user "$ANYCUBIC_APP_ID" >/dev/null 2>&1; then
  info "Anycubic Slicer Next ya está instalado."
else
  flatpak install --user --noninteractive "$ANYCUBIC_REMOTE_NAME" "$ANYCUBIC_APP_ID"
fi

echo "Configuración Flatpak completada."
