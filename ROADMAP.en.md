# ROADMAP — Carsai OS
> **English** | [Português](ROADMAP.md)

> Board of phases and the version train. The detailed exit criteria of
> each phase live in [`docs/07-roadmap.en.md`](docs/07-roadmap.en.md); this
> file is the **current status**, updated with each delivery.

Last updated: 2026-12-16

## What is already done

### Phase 1 — Base ✅
- [x] Bootable ISO built by CI on every push (`Build ISO`, green)
- [x] live-build on Debian 12 bookworm, amd64, XFCE, `--apt-recommends false`
- [x] Trimmed services (cups/bluetooth/modemmanager/avahi), sysctl + zram

### Phase 2 — Identity ✅
- [x] **Carsai-branded boot flow**: syslinux/GRUB splash (neon HUD, PT),
      Plymouth `carsai` theme (logo + version + "A iniciar sistema" +
      progress bar), dedicated lock screen wallpaper, live-session auto-login
- [x] 4 complete themes (GTK3 + generated **xfwm4** + terminal schemes)
- [x] `carsai-theme-selector` (GTK, xfwm4, wallpaper and terminal in one go)
- [x] Per-theme wallpapers, logo, ASCII art; branded LightDM
- [x] **Rich statusbar**: whiskermenu, pager, genmon (`carsai-statusbar`:
      CPU %, RAM %, network ↓/↑), systemload, tray, volume, clock with seconds
- [x] **Bottom dock** centred (Win11 style) with intellihide and grouped tasklist
- [x] **Windows-style shortcuts**: Win (menu), Win+E/R/D/L/V, snap Win+arrows,
      workspaces Ctrl+Win+arrows / Win+1..4, Ctrl+Alt+Del, PrintScreen
- [x] Hacker banner on first boot (ASCII, neofetch, cheat sheet)

### Phase 3 — Windows (.exe) ✅
- [x] 64-bit **and 32-bit** Wine (i386 multiarch enabled in the build) + winetricks
- [x] `carsai-exe app.exe` (terminal) and opening .exe files by double-click in Thunar
- [x] Limitations documented (chapter 04)

### Phase 4 — Android (.apk) 🔶 (under validation)
- [x] `scripts/install-waydroid.sh` (official Waydroid repo + weston)
- [x] `carsai-android` — phone-style launcher in a nested window (X11)
- [x] **Android 10 by default** (LineageOS 17.1, official images via
      `/etc/waydroid-extra/images`; `ANDROID=latest` keeps the current OTA)
- [ ] Validation on VM/real hardware (binder, kernel modules, GAPPS vs vanilla)

### Phase 5 — Installer and refinement 🔶 (in progress)
- [x] **Install assistant** with a PC scan (CPU/RAM/disk/GPU/UEFI/network)
      plus optional feature toggles; applied on first boot by
      `carsai-features-apply`
- [x] **W11 look**: picom (acrylic blur, rounded corners, soft shadows) with
      an xfwm4 fallback, translucent panel/start menu, restyled greeter with
      spaced indicators + onboard virtual keyboard
- [x] **Input fix**: xserver-xorg-input-all/video-all + firmware
      (iwlwifi/realtek/atheros/amd) + VirtualBox/SPICE guest tools
- [x] **App stack**: Chrome (Chromium fallback), LibreOffice, `carsai-ai`
      (online + offline Ollama), OpenCode, **Rustyfiles as default file
      manager** + ArtCraft from GitHub releases (`carsai-github-apps`)
- [x] Every language (full UTF-8 locales) and every timezone
- [x] **Calamares** in the ISO with `carsai` branding and an "Install Carsai OS" launcher
- [x] `carsai-update` (APT update) and `carsai-doctor` (bug report)
- [x] Revised memory targets: **≤ 800 MB idle, minimum 2 GB**
- [x] **Install assistant**: PC scan + optional features
      (`carsai-install-assistant` → Calamares → `carsai-setup` on first boot)
- [x] **Tablet mode** + touch/pen support (ch. 10)
- [x] **All languages and zones** (`locales-all`, Noto CJK/emoji; ch. 11)
- [x] **Apps + AI** (ch. 12): Brave, LibreOffice, VLC/Timeshift/GParted/
      GUFW/Flatpak preinstalled; GitHub app store (`carsai-appstore`:
      OpenCode, Ollama, ArtCraft, RustyFiles) and the AI hub
      (`carsai-ai`: online providers + offline models via Ollama)
- [ ] Installer testing in a VM (BIOS + UEFI)
- [ ] Official idle measurement (`free -m`) in a 2 GB VM
- [ ] Final services audit and **0.1.0-beta** release

## Version train

| Version | Planned content | Status |
| --- | --- | --- |
| **v0.1.0-alpha** | First public ISO: Windows+hacker shell, Wine, statusbar, themes | ✅ released ([release](https://github.com/carsaimz/carsai-os/releases/tag/v0.1.0-alpha)) |
| **v0.1.1-alpha** | Calamares installer, `carsai-update`, `carsai-doctor`, revised RAM targets | ✅ released ([release](https://github.com/carsaimz/carsai-os/releases/tag/v0.1.1-alpha)) |
| **v0.1.2-alpha** | Install assistant (scan + optional features), centred Win11 dock, tablet mode/touch, Android 10 (Waydroid 17.1), all languages/zones, icon theme, xfwm4 HUD, bilingual docs, apps + AI (Brave, LibreOffice, GitHub app store, online/offline AI hub) | ✅ released ([release](https://github.com/carsaimz/carsai-os/releases/tag/v0.1.2-alpha)) |
| **v0.1.3-alpha** | Carsai-branded boot flow (syslinux/GRUB splash + Plymouth "A iniciar sistema"), live auto-login, greeter keyboard/touchpad fix, W11 look with picom (blur/acrylic), browser/file-manager wrappers, Rustyfiles app-store fix | 🚧 code on `main`; publish after ISO validation |
| **v0.2.0-alpha** | Tested installer (BIOS+UEFI), idle measurement in a 2 GB VM, services tuning | 📋 planned |
| **v0.1.0-beta** | Phase 5 closed: real hardware ≥ 2 machines, user docs, public release with checksums | 📋 planned |
| **1.0** | First stable for the general public (Debian base of the time) | 🔭 vision |

## Immediate next steps

1. Follow the **v0.1.3-alpha** tag CI (*Release ISO*) and validate the
   attached ISO + sha256;
2. Test the new session flow in a VM: boot splash (BIOS + UEFI), Plymouth
   "A iniciar sistema", password-free auto-login, greeter keyboard/touchpad,
   W11 look (picom: blur/corners), Rustyfiles via the app store;
3. Test the ISO in a VM: live boot, `free -m` at idle (target ≤ 800 MB),
   install assistant + Calamares on a virtual disk (BIOS and UEFI);
4. Validate Android 10 (`install-waydroid.sh` + `carsai-android`) in a VM
   with ≥ 4 GB of RAM (binder/kernel) and record results in chapter 05;
5. Screenshots galleries + release notes.

## How we decide what gets in

Anti-overengineering criterion (chapter 06): Debian apt before packaging
from scratch; scripts instead of daemons; container before VM; and no
feature that pushes idle above the target without a documented decision.
A phase only closes with measured numbers, not feelings.
