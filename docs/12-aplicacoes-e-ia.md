# 12 — Aplicações e IA

> [English](12-aplicacoes-e-ia.en.md) | **Português**

> O Carsai OS vem com uma pilha de aplicações orientada ao utilizador:
> o essencial já vem na ISO, e as apps diferenciadoras são instaladas
> directamente das releases do GitHub, não dos catálogos clássicos do
> Debian quando isso traz valor.

## 12.1 Já incluído na ISO

Pre-instalados de fábrica (ver
`build/live/config/package-lists/apps.list.chroot`):

| Categoria | Aplicação | Notas |
| --- | --- | --- |
| Navegador | **Brave** | Baseado em Chromium, focado em privacidade; repositório oficial da Brave com chave assinada incluída na ISO |
| Office | **LibreOffice** Writer / Calc / Impress | Interface PT e EN incluídas (`libreoffice-l10n-pt-pt`, `libreoffice-l10n-en-us`) |
| Multimédia | **VLC** | Reprodução universal de áudio/vídeo |
| Sistema | **GParted** | Particionamento gráfico |
| Sistema | **Timeshift** | Snapshots de sistema (estilo Restore do Windows) |
| Sistema | **GUFW** | Firewall gráfica sobre `ufw` |
| Apps | **Flatpak** + Flathub | Remoto Flathub pré-configurado; escolha as apps que quiser |
| Arquivos | **p7zip-full** | zip/7z/rar de leitura via XArchiver |

## 12.2 Carsai App Store — apps de GitHub

O Carsai OS **prefere apps publicadas directamente no GitHub** quando elas
acrescentam valor ao utilizador, em vez de substituí-las por equivalentes
genéricos dos repositórios. A ferramenta é o `carsai-appstore`, com
lançador **"Carsai App Store"** no menu de aplicações.

```console
$ carsai-appstore            # gestor gráfico (yad)
$ carsai-appstore --list     # tabela: app, repositório, tipo, estado
$ carsai-appstore --install opencode
$ carsai-appstore --remove artcraft
```

O catálogo vive em `/usr/share/carsai/github-apps.conf` (fonte:
`config/github-apps.conf` no repositório), uma linha por app:

```
id|owner/repo|asset-regex|tipo|descrição-PT|descrição-EN
```

Tipos suportados: `deb` (release `.deb` instalada com apt) e `tarzst`
(release `.tar.zst` extraída em `/usr/local`).

Catálogo actual:

| App | Repositório | Conteúdo | Estado Linux |
| --- | --- | --- | --- |
| **OpenCode** | `opencode-ai/opencode` | Agente de codificação com IA no terminal (~14 MB) | ✅ `opencode-linux-amd64.deb` |
| **Ollama** | `ollama/ollama` | Motor de IA local para modelos offline (~1.6 GB) | ✅ `ollama-linux-amd64.tar.zst` |
| **ArtCraft** | `storytold/artcraft` | Suite de criação para artistas e criadores (~48 MB) | ✅ `artcraft-*-linux-x86_64.deb` |
| **RustyFiles** | `gelenmedya/rustyfiles` | Gestor de ficheiros em Rust (tabs, dual-pane, GPU) | ⚠️ a upstream publica apenas builds Windows/macOS; a entrada reporta a ausência de asset Linux em vez de falhar |

O gestor resolve sempre a *latest release* do repositório via API do
GitHub, mostra o progresso da descarga (yad), instala com
`apt-get install ./ficheiro.deb` (com `apt-get update` prévio) ou extrai
o tarball para `/usr/local`, e o estado aparece na coluna "Estado".

Quando o RustyFiles publicar uma build Linux, a instalação passa a
registá-lo automaticamente como gestor de ficheiros predefinido
(`xdg-mime default rustyfiles.desktop inode/directory`).

## 12.3 Carsai AI — central de IA (online + offline)

O `carsai-ai` (lançador **"Carsai AI"** no menu) unifica os dois modos de
IA pedidos para o sistema:

**Online — provedores via API.** Qualquer endpoint compatível com OpenAI
(`chat/completions`):

| Provedor | URL predefinida |
| --- | --- |
| OpenAI | `https://api.openai.com/v1/chat/completions` |
| OpenRouter | `https://openrouter.ai/api/v1/chat/completions` |
| Groq | `https://api.groq.com/openai/v1/chat/completions` |
| Google Gemini | `https://generativelanguage.googleapis.com/v1beta/openai/chat/completions` |
| Personalizado / self-hosted | o URL que quiser (OpenAI-compatível) |

```console
$ carsai-ai setup            # formulário yad: URL, chave de API, modelo
$ carsai-ai chat "resume a constituição moçambicana em 5 pontos"
$ carsai-ai status
```

A configuração é guardada em `~/.config/carsai/ai.conf` com permissões
`0600` (a chave de API nunca sai do PC; os pedidos vão directamente do
utilizador ao provedor, sem intermediários do Carsai OS).

**Offline — modelos locais via Ollama.** Para PCs com menos de 8 GB de
RAM, o objectivo é usar modelos pequenos:

```console
$ carsai-ai offline install            # instala o motor (app store)
$ carsai-ai offline pull gemma2:2b     # descarga do modelo (~1.6 GB motor + ~1.6 GB modelo)
$ carsai-ai offline run gemma2:2b      # conversa no terminal
$ carsai-ai offline list
```

Sugestões de modelos leves: `gemma2:2b`, `qwen2.5:3b`, `phi3:mini`,
`llama3.2:3b`. O motor é instalado a pedido (toggle "IA offline" no
assistente ou `carsai-ai offline install`) porque a release do Ollama
tem ~1.6 GB — não faz sentido ocupar a ISO com um motor que nem todos
os PCs com 2 GB de RAM conseguem usar.

## 12.4 Integração com o assistente de instalação

O assistente (capítulo 09) passou a oferecer três toggles opcionais novos,
pré-desactivados e aplicados no primeiro arranque pelo `carsai-setup`
via app store:

| Toggle no assistente | Chave em `features.json` | Acção no primeiro arranque |
| --- | --- | --- |
| IA offline (Ollama) | `ai_offline` | `carsai-appstore --install ollama --quiet` |
| OpenCode (IA de código) | `opencode` | `carsai-appstore --install opencode --quiet` |
| ArtCraft (criação) | `artcraft` | `carsai-appstore --install artcraft --quiet` |

O toggle "Office" foi removido: o LibreOffice passou a vir dentro da ISO,
porque é uma ferramenta vital e não um extra.

## 12.5 Limitações conhecidas

- **RustyFiles**: sem build Linux publicada pela upstream (a data desta
  versão). A entrada existe na app store e reporta o estado com clareza;
  o gestor de ficheiros do sistema continua a ser o Thunar. Um port
  comunitário (`osvaldodelcompare-rgb/rustyfiles-linux`) existe mas ainda
  não publica releases.
- **Ollama**: motor + modelo ocupam ~3 GB em disco; máquinas com 2 GB de
  RAM ficam-se pelo modo online.
- **API do GitHub sem autenticação**: limite de 60 pedidos/hora por IP —
  suficiente para uso pessoal; a app store mostra erro claro se atingir.
