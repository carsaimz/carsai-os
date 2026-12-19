# 11 — Idiomas, localização e fusos horários

> [English](11-idiomas-e-localizacao.en.md) | **Português**

> O Carsai OS vem com **todos os idiomas e fusos horários possíveis**: a ISO
> traz todas as configurações regionais pré-compiladas, fontes para todos os
> sistemas de escrita e o Calamares permite escolher qualquer combinação na
> instalação.

## 11.1 O que está na ISO

| Componente | Papel |
| --- | --- |
| `locales-all` | **Todas** as configurações regionais (locales) pré-compiladas — qualquer idioma funciona sem gerar nada depois da instalação |
| `tzdata` | Base completa de fusos horários (todas as cidades/regiões do `zone.tab`) |
| `fonts-noto-core` | Latim, cirílico, grego, árabe, hebraico, devanagari, tailandês, etc. |
| `fonts-noto-cjk` | Chinês, japonês e coreano |
| `fonts-noto-color-emoji` | Emoji a cores |
| `fonts-jetbrains-mono` | Identidade monoespaçada do sistema |
| `xkeyboard-config` (via Xorg) | Todos os layouts de teclado disponíveis nas Configurações |

Custo honesto: `locales-all` aumenta a ISO e o sistema instalado (centenas
de MB em disco) — é o preço de "todos os idiomas possíveis" sem passos
extra. A RAM não é afectada.

## 11.2 Escolher idioma e fuso na instalação

No Calamares (páginas **Welcome/Language** e **Locale**):

- **Idioma**: qualquer um dos disponíveis — os apps XFCE e os utilitários
  Debian trazem as traduções embutidas nos próprios pacotes;
- **Fuso horário**: selector global por região/cidade (todos os do `tzdata`);
- **Teclado**: qualquer layout (`xkeyboard-config`), com teste ao vivo.

## 11.3 Sessão live e mudança pós-instalação

- A sessão live arranca com `timezone=Africa/Maputo` (`bootappend-live`) —
  mude quando quiser; não é preciso gerar locales (`dpkg-reconfigure
  locales`), todas já vêm geradas; basta definir o idioma e o fuso:
  ```console
  $ timedatectl set-timezone America/Sao_Paulo
  $ localectl set-locale pt_PT.UTF-8     # ou qualquer outro locale
  ```
- No sistema instalado, o Calamares grava a escolha em `/etc/default/locale`
  e `/etc/localtime` (módulos `locale` + `localecfg` + `hwclock`);
- **Modo tablet** e temas são independentes do idioma (os scripts do sistema
  usam mensagens simples, PT/EN nos docs).

## 11.4 Como testar

1. Arrancar a ISO e verificar `locale -a | wc -l` (centenas de locales);
2. No Calamares, escolher um par exótico (ex.: japonês + Tóquio) e confirmar
   que a sessão instalada abre traduzida e no fuso certo;
3. Verificar cobertura de fontes: abrir um texto com chinês (中文), árabe
   (العربية), devanagari (हिन्दी) e emoji;
4. `timedatectl list-timezones | wc -l` → centenas de fusos.
