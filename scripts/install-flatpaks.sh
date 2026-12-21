#!/usr/bin/env bash
# Instala o comprueba Anycubic Slicer Next mediante Flatpak.
# Se puede ejecutar de forma independiente, sin reconstruir NixOS.
set -euo pipefail

APP_ID="io.github.minetech13.AnycubicSlicer"
REMOTE_NAME="anycubic-slicer"
REMOTE_URL="https://minetech13.github.io/anycubic-slicer-next/anycubic-slicer.flatpakrepo"

info() { echo "  [✓] $*"; }
die() { echo "  [✗] $*" >&2; exit 1; }

command -v flatpak >/dev/null 2>&1 || die "Flatpak no está instalado."

echo "Configurando Anycubic Slicer Next..."

flatpak remote-add --user --if-not-exists "$REMOTE_NAME" "$REMOTE_URL"

if flatpak info --user "$APP_ID" >/dev/null 2>&1; then
  info "Anycubic Slicer Next ya está instalado."
else
  flatpak install --user --noninteractive "$REMOTE_NAME" "$APP_ID"
fi

echo "Listo. Puedes abrir Anycubic Slicer Next desde el menú de aplicaciones."
