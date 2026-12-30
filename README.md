# NixOS – Configuración

[![Nix](https://github.com/andresmarinabad/nixos/actions/workflows/nix.yml/badge.svg?branch=main)](https://github.com/andresmarinabad/nixos/actions/workflows/nix.yml)

Flake con una configuración de host llamada **Nix** (equipo de casa, archivos en `hosts/home/`) y un usuario: **andres**.

## Instalación rápida

```bash
git clone https://github.com/andresmarinabad/nixos ~/code/personal/nixos
cd ~/code/personal/nixos
./scripts/bootstrap.sh
```

El bootstrap verifica la clave age, prepara el enlace `/etc/nixos`, activa la configuración `.#Nix` y después procesa la lista de repositorios personales definida en `scripts/bootstrap.sh`. Las entradas de ejemplo `REPO-1`, `REPO-2` y `REPO-3` se omiten hasta que se sustituyan por repositorios reales.

Antes de ejecutarlo, copia la clave age privada a `~/.ssh/master`. Es necesaria para descifrar la contraseña y la clave SSH de GitHub.

El bootstrap **no instala aplicaciones Flatpak**. Para configurar Flathub e instalar Anycubic Slicer Next, ejecuta su script por separado:

```bash
./scripts/flatpak.sh
```

## Hardware y discos

El hardware del host está en `hosts/home/`. En un equipo nuevo, regenera `hosts/home/hardware-configuration.nix` y revisa el UUID de `/mnt/data` en `config/common/system.nix`.

La definición Disko está en `hosts/home/disko.nix`. No se importa en `configuration.nix` ni se usa durante los rebuilds normales; sirve para preparar el disco desde una ISO. Comprueba que `device` apunta al disco correcto antes de ejecutarla, ya que el modo indicado abajo destruye y formatea ese dispositivo.

```bash
sudo nix \
  --experimental-features "nix-command flakes" \
  run github:nix-community/disko/latest -- \
  --mode destroy,format,mount \
  ./hosts/home/disko.nix
```

Después de montar el sistema, continúa con la instalación de NixOS y la configuración de este repositorio.

## Rebuild

Desde cualquier directorio:

```bash
nr   # nh os switch -H Nix
```

El alias usa el nombre de configuración `Nix`; `/etc/nixos` apunta al checkout de este repositorio.

## Secretos (agenix)

Los secretos cifrados están en `config/agenix/`. Se cifran para la clave pública declarada en `config/agenix/secrets.nix` y se descifran usando `~/.ssh/master`.

- `pass-andres.age`: hash de contraseña de inicio de sesión.
- `github-andres.age`: clave SSH privada, desplegada en `~/.ssh/andres`.

Para añadir un secreto, desde la raíz del repositorio:

```bash
nix run github:ryantm/agenix -- -e config/agenix/nuevo-secreto.age
```

Añade la entrada correspondiente en `config/agenix/secrets.nix`, decláralo en `config/agenix/default.nix` y añade el archivo cifrado a Git.

## Formato y CI

Formatea los archivos Nix con:

```bash
nix fmt
```

Para revisar patrones problemáticos y código Nix sin uso, ejecuta desde el repo:

```bash
nixlint
```

El alias ejecuta `statix check .` y `deadnix --fail .`. `statix fix .` puede corregir automáticamente algunos patrones; revisa el diff antes de conservar esos cambios. `deadnix` se usa aquí solo para detectar código sin uso, sin borrarlo automáticamente.

GitHub Actions ejecuta `nix flake check --no-build`, ambos linters y un dry-build de `nixosConfigurations.Nix` en cada push o pull request a `main`.
