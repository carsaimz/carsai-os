# 11 — Languages, localization and time zones

> **English** | [Português](11-idiomas-e-localizacao.md)

> Carsai OS ships with **all possible languages and time zones**: the ISO
> brings every locale precompiled, fonts for every writing system, and
> Calamares lets you pick any combination during installation.

## 11.1 What is in the ISO

| Component | Role |
| --- | --- |
| `locales-all` | **Every** locale precompiled — any language works with no post-install locale generation |
| `tzdata` | Complete time zone database (every region/city in `zone.tab`) |
| `fonts-noto-core` | Latin, Cyrillic, Greek, Arabic, Hebrew, Devanagari, Thai, etc. |
| `fonts-noto-cjk` | Chinese, Japanese and Korean |
| `fonts-noto-color-emoji` | Colour emoji |
| `fonts-jetbrains-mono` | System monospace identity |
| `xkeyboard-config` (via Xorg) | Every keyboard layout available in Settings |

Honest cost: `locales-all` grows the ISO and the installed system (hundreds
of MB on disk) — that is the price of "all possible languages" with no extra
steps. RAM is not affected.

## 11.2 Choosing language and zone at install time

In Calamares (the **Welcome/Language** and **Locale** pages):

- **Language**: any of the available ones — XFCE apps and Debian utilities
  ship their translations inside the packages themselves;
- **Time zone**: global region/city picker (everything in `tzdata`);
- **Keyboard**: any layout (`xkeyboard-config`), with live testing.

## 11.3 Live session and post-install changes

- The live session boots with `timezone=Africa/Maputo` (`bootappend-live`) —
  change it in the session at any time; no `dpkg-reconfigure locales` is
  needed (every locale is already generated); just set the language and zone:
  ```console
  $ timedatectl set-timezone America/Sao_Paulo
  $ localectl set-locale pt_PT.UTF-8     # or any other locale
  ```
- On the installed system, Calamares writes the choice to
  `/etc/default/locale` and `/etc/localtime` (the `locale` + `localecfg` +
  `hwclock` modules);
- **Tablet mode** and themes are language-independent (system scripts use
  simple messages; docs are PT/EN).

## 11.4 How to test

1. Boot the ISO and check `locale -a | wc -l` (hundreds of locales);
2. In Calamares pick an unusual pair (e.g. Japanese + Tokyo) and confirm the
   installed session opens translated and on the right zone;
3. Check font coverage: open text with Chinese (中文), Arabic (العربية),
   Devanagari (हिन्दी) and emoji;
4. `timedatectl list-timezones | wc -l` → hundreds of zones.
