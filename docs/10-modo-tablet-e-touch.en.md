# 10 — Tablet mode, touch screens and pen

> **English** | [Português](10-modo-tablet-e-touch.md)

> Carsai OS supports laptops and tablets with touch screens and a stylus
> straight from the ISO. This chapter documents the components, tablet mode
> and the v0.1.x limits.

## 10.1 Components

| Component | Role |
| --- | --- |
| `xserver-xorg-input-libinput` (Xorg) | Multitouch touch screens, tap to click, natural scrolling |
| `xserver-xorg-input-wacom` | Pens/stylus (Wacom and compatible: pressure, eraser, buttons) |
| `libinput-tools` | Diagnosis (`libinput list-devices`, `libinput debug-events`) |
| `onboard` | On-screen keyboard for tablet mode |
| `carsai-tablet-mode` | Toggles tablet mode (panels, DPI, keyboard) |

`xinput` (from `xorg`) lists the devices — the install assistant uses it to
detect touch/pen and pre-select tablet mode.

## 10.2 Tablet mode (`carsai-tablet-mode`)

```console
$ carsai-tablet-mode on|off|toggle|status   # toggle is the default
```

When enabled:

- panels: 30 → **44 px** (top) and dock 46 → **64 px** (bigger targets);
- text DPI: 96 → **120** (`/Xft/DPI` in xsettings);
- double-click time: 400 → **500 ms** (less precise taps);
- **onboard** starts with the session (on-screen keyboard always available);
- `status` lists the detected touch/pen devices.

The state lives in `~/.config/carsai/tablet-mode`; there is a menu launcher
(**"Carsai Tablet Mode"** → Settings) and a notification confirms each
change. To go back: `carsai-tablet-mode off` (DPI returns to -1, the X
server default).

## 10.3 Click behaviour (Windows style)

- Desktop icons open with a **double click**;
- Dock/taskbar icon: first click activates, clicking again minimizes;
- Double click on the title bar maximizes; **Win + arrows** splits the screen;
- The **Windows key (Super)** opens the menu (Win11-style) — the same
  behaviour as the Windows Start button;
- Right click opens context menus on the desktop, files and panels.

## 10.4 Deliberate limits (v0.1.x)

- **No multi-touch gestures** (3-finger workspace switching, etc.) — xfwm4
  does not process gestures; evaluating `touchegg` for the 0.2.x roadmap;
- **Automatic screen rotation** (accelerometer) is not configured — manual
  rotation via Settings → Display works;
- Active/non-Wacom pens rely on the generic kernel driver (most work through
  `hid`/`i2c-hid` with no configuration).

## 10.5 How to test

1. VM with a virtual touch screen (QEMU `-device usb-tablet`) or a real
   tablet: confirm tap, drag and long-press right click;
2. `carsai-tablet-mode on` → measure the panels (`xfconf-query -c
   xfce4-panel -p /panels/panel-1/size`) and DPI (`/Xft/DPI`);
3. `carsai-tablet-mode status` → lists touch/pen;
4. In the install assistant, with touch detected, confirm "Modo tablet /
   touch" comes pre-enabled.
