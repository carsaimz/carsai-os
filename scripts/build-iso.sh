#!/usr/bin/env bash
# Carsai OS - ISO build orchestrator.
#
# 1. Syncs themes + branding into the live-build includes tree
#    (single source of truth stays in themes/ and branding/).
# 2. Runs lb build (requires root or sudo).
#
# Output: build/live/*.iso + build/carsai-os-build.log
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
BUILD_DIR="$ROOT/build/live"
THEMES_SRC="$ROOT/themes"
BRANDING_SRC="$ROOT/branding"
INC="$BUILD_DIR/config/includes.chroot"

# repo-src-name -> installed-name (installed names must match ThemeName)
declare -A THEMES=(
        [carsai-neon]=Carsai-Neon
        [carsai-dark-minimal]=Carsai-Dark-Minimal
        [carsai-retrowave]=Carsai-Retrowave
        [carsai-light-tech]=Carsai-Light-Tech
)

log() { printf '\n[carsai-os] %s\n' "$*"; }

if [ "$(id -u)" -eq 0 ]; then SUDO=""; else SUDO="sudo"; fi

as_root() {
        if [ -n "$SUDO" ]; then
                "$SUDO" "$@"
        else
                "$@"
        fi
}

log "Syncing GTK themes into includes tree..."
mkdir -p "$INC/usr/share/themes"
for src in "${!THEMES[@]}"; do
        dest="${THEMES[$src]}"
        rm -rf "$INC/usr/share/themes/$dest"
        cp -r "$THEMES_SRC/$src" "$INC/usr/share/themes/$dest"
done

log "Syncing wallpapers..."
mkdir -p "$INC/usr/share/backgrounds/carsai"
cp "$BRANDING_SRC"/wallpapers/*.png "$INC/usr/share/backgrounds/carsai/"

log "Syncing ASCII art + distributor icon..."
mkdir -p "$INC/usr/share/carsai"
cp "$BRANDING_SRC/carsai-ascii.txt" "$INC/usr/share/carsai/ascii.txt"
mkdir -p "$INC/usr/share/icons/hicolor/scalable/apps"
cp "$BRANDING_SRC/logo/carsai-os-icon.svg" \
        "$INC/usr/share/icons/hicolor/scalable/apps/carsai-os.svg"

log "Syncing the Carsai icon theme (Adwaita override)..."
rm -rf "$INC/usr/share/icons/carsai"
cp -r "$THEMES_SRC/icons/carsai" "$INC/usr/share/icons/carsai"

log "Installing theme selector to /usr/local/bin..."
mkdir -p "$INC/usr/local/bin"
install -m 0755 "$THEMES_SRC/selector/carsai-theme-selector" \
        "$INC/usr/local/bin/carsai-theme-selector"

log "Installing system scripts to /usr/local/bin..."
for script in "$ROOT"/scripts/system/*; do
        install -m 0755 "$script" "$INC/usr/local/bin/$(basename "$script")"
done

log "Installing the Android 10 (Waydroid) installer to /usr/local/bin..."
install -m 0755 "$ROOT/scripts/install-waydroid.sh" \
        "$INC/usr/local/bin/install-waydroid"

log "Installing the GitHub app store manifest..."
mkdir -p "$INC/usr/share/carsai"
install -m 0644 "$ROOT/config/github-apps.conf" \
        "$INC/usr/share/carsai/github-apps.conf"

log "Installing terminal colour schemes..."
mkdir -p "$INC/usr/share/carsai/terminal"
cp "$THEMES_SRC"/terminal/xfce4/*.theme "$INC/usr/share/carsai/terminal/"
cp "$THEMES_SRC"/terminal/tilix/*.json "$INC/usr/share/carsai/terminal/"

log "Syncing boot branding (splash + plymouth)..."
BOOT_SRC="$ROOT/branding/boot"
mkdir -p "$BUILD_DIR/config/bootloaders/syslinux_common" \
        "$BUILD_DIR/config/bootloaders/grub-pc/live-theme"
cp "$BOOT_SRC/isolinux/splash.png" \
        "$BUILD_DIR/config/bootloaders/syslinux_common/splash.png"
cp "$BOOT_SRC/grub/splash.png" "$BUILD_DIR/config/bootloaders/grub-pc/splash.png"
cp "$BOOT_SRC/plymouth/logo.png" "$BOOT_SRC/plymouth/track.png" \
        "$BOOT_SRC/plymouth/fill.png" "$INC/usr/share/plymouth/themes/carsai/"

# inject the release version into the plymouth script
VERSION="$(sed -n 's/^## \[\?\(v\?[0-9][0-9.]*[-a-z0-9.]*\)\]\?.*/\1/p' "$ROOT/CHANGELOG.md" | head -1)"
[ -n "$VERSION" ] || VERSION="dev"
sed -i "s|version_string = \"\";|version_string = \"${VERSION}\";|" \
        "$INC/usr/share/plymouth/themes/carsai/carsai.script"

chmod +x "$BUILD_DIR"/config/hooks/live/*.hook.chroot

log "Installing the Android launcher to /usr/local/bin..."
install -m 0755 "$ROOT/scripts/carsai-android" "$INC/usr/local/bin/carsai-android"

log "Applying live-build configuration..."
chmod +x "$BUILD_DIR/auto/config" "$BUILD_DIR/auto/build" "$BUILD_DIR/auto/clean"
(cd "$BUILD_DIR" && as_root ./auto/config)

log "Running live-build (30-60 min on the first run)..."
cd "$BUILD_DIR"
as_root lb build 2>&1 | tee "$ROOT/build/carsai-os-build.log"

log "Done. ISO:"
ls -lh "$BUILD_DIR"/*.iso
