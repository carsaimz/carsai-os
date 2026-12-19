# 10 — Modo tablet, ecrãs touch e caneta

> [English](10-modo-tablet-e-touch.en.md) | **Português**

> O Carsai OS suporta portáteis e tablets com ecrã touch e caneta (stylus)
> desde a ISO. Este capítulo documenta os componentes, o modo tablet e os
> limites da v0.1.x.

## 10.1 Componentes

| Componente | Papel |
| --- | --- |
| `xserver-xorg-input-libinput` (Xorg) | Ecrãs touch multitouch, toque para clicar, rolagem natural |
| `xserver-xorg-input-wacom` | Canetas/stylus (Wacom e compatíveis: pressão, apagar, botões) |
| `libinput-tools` | Diagnóstico (`libinput list-devices`, `libinput debug-events`) |
| `onboard` | Teclado no ecran para modo tablet |
| `carsai-tablet-mode` | Alterna o modo tablet (paineis, DPI, teclado) |

O `xinput` (do `xorg`) lista os dispositivos — o assistente de instalação
usa-o para detectar touch/caneta e pré-seleccionar o modo tablet.

## 10.2 Modo tablet (`carsai-tablet-mode`)

```console
$ carsai-tablet-mode on|off|toggle|status   # toggle por omissão
```

Quando activo:

- painéis: 30 → **44 px** (estado) e dock 46 → **64 px** (alvos maiores);
- DPI de texto: 96 → **120** (`/Xft/DPI` no xsettings);
- tempo de duplo-clique: 400 → **500 ms** (toque menos preciso);
- **onboard** arranca com a sessão (teclado no ecran sempre disponível);
- `status` lista os dispositivos touch/caneta detectados.

O estado fica em `~/.config/carsai/tablet-mode`; há um lançador no menu
(**"Modo Tablet do Carsai"** → Configurações) e a notificação confirma cada
alteração. Para voltar ao normal: `carsai-tablet-mode off` (DPI volta a -1,
ou seja, o padrão do servidor X).

## 10.3 Comportamento de cliques (estilo Windows)

- Ícones do ambiente de trabalho abrem com **duplo clique**;
- Ícone do dock/taskbar: 1.º clique activa, clique de novo minimiza;
- Duplo clique na barra de título maximiza; **Win + setas** dividem o ecrã;
- **Tecla Windows (Super)** abre o menu (Win11-style) — mesmo comportamento
  que o botão Iniciar do Windows;
- Botão direito abre menus de contexto no desktop, ficheiros e painéis.

## 10.4 Limites deliberados (v0.1.x)

- **Sem gestos multi-touch** (3 dedos trocar de área de trabalho, etc.) — o
  xfwm4 não processa gestos; avaliar `touchegg` no roteiro 0.2.x;
- **Rotação de ecrã** automática (acelerómetro) não configurada — rotação
  manual via Configurações → Ecrã funciona;
- Canetas activas/não-Wacom dependem do driver genérico do kernel (a maioria
  funciona via `hid`/`i2c-hid` sem configuração).

## 10.5 Como testar

1. VM com ecrã touch virtual (QEMU `-device usb-tablet`) ou tablet real:
   confirmar toque, arrastar e clique-direito de pressão longa;
2. `carsai-tablet-mode on` → medir painéis (`xfconf-query -c xfce4-panel
   -p /panels/panel-1/size`) e DPI (`/Xft/DPI`);
3. `carsai-tablet-mode status` → lista touch/caneta;
4. No assistente de instalação, com touch detectado, confirmar que
   "Modo tablet / touch" vem pré-activado.
