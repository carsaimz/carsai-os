#!/usr/bin/env bash
# install-waydroid.sh - Android (.apk) support for an installed Carsai OS.
#
# Default Android version: 10 (LineageOS 17.1) - the idea is to run well on
# PCs with LESS than 8 GB of RAM. The Android 10 images are the last
# LineageOS 17.1 builds published by the Waydroid project on SourceForge and
# are installed through the official custom-images path
# (/etc/waydroid-extra/images, see docs.waydro.id/faq/using-custom-waydroid-images).
#
#   sudo ./install-waydroid.sh              Android 10 (default)
#   ANDROID=latest sudo ./install-waydroid.sh   current OTA default (Android 13)
#
# NOT for the live ISO session: changes are lost on reboot in live mode.
# Run on an installed system with internet access.
set -euo pipefail

ANDROID="${ANDROID:-10}"
SF_BASE="https://sourceforge.net/projects/waydroid/files/images"
SYS_LIST="$SF_BASE/system/lineage/waydroid_x86_64/?format=json"
VEN_LIST="$SF_BASE/vendor/waydroid_x86_64/?format=json"
# Known-good Android 10 (LineageOS 17.1) pair, used when the listing cannot
# be resolved (offline mirror, blocked CDN, changed layout...).
SYS_171_FALLBACK="$SF_BASE/system/lineage/waydroid_x86_64/lineage-17.1-20210920-VANILLA-waydroid_x86_64-system.zip/download"
VEN_171_FALLBACK="$SF_BASE/vendor/waydroid_x86_64/lineage-17.1-20220723-MAINLINE-waydroid_x86_64-vendor.zip/download"

if [ "$(id -u)" -eq 0 ]; then SUDO=""; else SUDO="sudo"; fi

as_root() {
	if [ -n "$SUDO" ]; then "$SUDO" "$@"; else "$@"; fi
}

log() { printf '\n[carsai-android] %s\n' "$*"; }

sf_latest_171() {
	curl -fsSL --max-time 30 "$1" 2>/dev/null \
		| grep -o '"name": *"lineage-17\.1[^"]*\.zip"' \
		| sed 's/"name": *"//; s/"$//' | sort | tail -1
}

if ! grep -qiE 'debian|carsai' /etc/os-release; then
	log "aviso: este script foi feito para Debian/Carsai OS; continuar mesmo assim?"
	read -r -p "continuar? [s/N] " ans
	case "${ans,,}" in
		s* | y*) ;;
		*) exit 1 ;;
	esac
fi

log "instalando dependencias base..."
as_root apt-get update
as_root apt-get install -y --no-install-recommends \
	curl ca-certificates gnupg unzip weston

log "adicionando o repositorio oficial do Waydroid..."
if [ ! -f /usr/share/keyrings/waydroid.gpg ]; then
	TMP_KEY="$(mktemp)"
	curl -fsSL https://repo.waydro.id/waydroid.gpg -o "$TMP_KEY"
	as_root gpg --dearmor -o /usr/share/keyrings/waydroid.gpg "$TMP_KEY"
	rm -f "$TMP_KEY"
fi
as_root tee /etc/apt/sources.list.d/waydroid.list >/dev/null <<'REPO'
deb [signed-by=/usr/share/keyrings/waydroid.gpg] https://repo.waydro.id/ bookworm main
REPO

log "instalando Waydroid..."
as_root apt-get update
as_root apt-get install -y --no-install-recommends waydroid

log "activando o servico do container..."
as_root systemctl enable --now waydroid-container 2>/dev/null || true

if ! [ -e /dev/binderfs ] && ! as_root modprobe binder_linux 2>/dev/null; then
	log "AVISO: o kernel em execucao parece nao ter binder/binderfs."
	log "       O container Android pode nao arrancar neste kernel."
	log "       Veja docs/05-compatibilidade-android.md para kernels suportados."
fi

if [ "$ANDROID" = "10" ]; then
	log "resolvendo as imagens Android 10 (LineageOS 17.1) mais recentes..."
	SYS_ZIP="$(sf_latest_171 "$SYS_LIST")"
	VEN_ZIP="$(sf_latest_171 "$VEN_LIST")"
	if [ -n "${SYS_ZIP:-}" ]; then
		SYS_URL="$SF_BASE/system/lineage/waydroid_x86_64/$SYS_ZIP/download"
	else
		SYS_URL="$SYS_171_FALLBACK"
	fi
	if [ -n "${VEN_ZIP:-}" ]; then
		VEN_URL="$SF_BASE/vendor/waydroid_x86_64/$VEN_ZIP/download"
	else
		VEN_URL="$VEN_171_FALLBACK"
	fi
	log "system: $SYS_URL"
	log "vendor: $VEN_URL"

	TMP_DIR="$(mktemp -d)"
	log "descarregando imagens Android 10 (pode demorar alguns minutos)..."
	curl -fL --retry 3 --max-time 1800 -o "$TMP_DIR/system.zip" "$SYS_URL"
	curl -fL --retry 3 --max-time 1800 -o "$TMP_DIR/vendor.zip" "$VEN_URL"

	log "colocando as imagens em /etc/waydroid-extra/images/..."
	as_root mkdir -p /etc/waydroid-extra/images
	as_root unzip -o -j "$TMP_DIR/system.zip" -d /etc/waydroid-extra/images
	as_root unzip -o -j "$TMP_DIR/vendor.zip" -d /etc/waydroid-extra/images
	rm -rf "$TMP_DIR"

	log "inicializando o container com Android 10..."
	as_root waydroid init -f
else
	log "inicializando imagem Android padrao (OTA atual do projeto)..."
	as_root waydroid init
fi

log "instalando o launcher carsai-android..."
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
if [ -f "$SCRIPT_DIR/carsai-android" ]; then
	as_root install -m 0755 "$SCRIPT_DIR/carsai-android" /usr/local/bin/carsai-android
fi

log "concluido!"
log "uso:  carsai-android                (abre o Android em janela estilo telefone)"
log "apps:  waydroid app list | waydroid app launch <pacote>"
log "versao: ANDROID=latest sudo $0   (imagem OTA atual em vez de Android 10)"
