# 12 — Applications and AI

> **English** | [Português](12-aplicacoes-e-ia.md)

> Carsai OS ships a user-facing application stack: the essentials are in
> the ISO, and the differentiating apps install straight from GitHub
> releases instead of the classic Debian catalogue whenever that adds
> value.

## 12.1 Already inside the ISO

Preinstalled out of the box (see
`build/live/config/package-lists/apps.list.chroot`):

| Category | Application | Notes |
| --- | --- | --- |
| Browser | **Brave** | Chromium-based, privacy-first; official Brave APT repository with the signing key shipped in the ISO |
| Office | **LibreOffice** Writer / Calc / Impress | PT and EN UI included (`libreoffice-l10n-pt-pt`, `libreoffice-l10n-en-us`) |
| Media | **VLC** | Plays everything |
| System | **GParted** | Graphical partitioning |
| System | **Timeshift** | System snapshots (Windows Restore style) |
| System | **GUFW** | Graphical firewall on top of `ufw` |
| Apps | **Flatpak** + Flathub | Flathub remote preconfigured; pick the apps you want |
| Archives | **p7zip-full** | zip/7z/rar reading via XArchiver |

## 12.2 Carsai App Store — GitHub-first apps

Carsai OS **prefers apps published directly on GitHub** when they add
user value, rather than swapping them for generic catalogue equivalents.
The tool is `carsai-appstore`, with the **"Carsai App Store"** menu
launcher.

```console
$ carsai-appstore            # graphical manager (yad)
$ carsai-appstore --list     # table: app, repository, type, status
$ carsai-appstore --install opencode
$ carsai-appstore --remove artcraft
```

The catalogue lives in `/usr/share/carsai/github-apps.conf` (source:
`config/github-apps.conf` in the repository), one line per app:

```
id|owner/repo|asset-regex|type|description-pt|description-en
```

Supported types: `deb` (release `.deb` installed with apt) and `tarzst`
(release `.tar.zst` extracted to `/usr/local`).

Current catalogue:

| App | Repository | What it is | Linux status |
| --- | --- | --- | --- |
| **OpenCode** | `opencode-ai/opencode` | AI coding agent for the terminal (~14 MB) | ✅ `opencode-linux-amd64.deb` |
| **Ollama** | `ollama/ollama` | Local AI engine for offline models (~1.6 GB) | ✅ `ollama-linux-amd64.tar.zst` |
| **ArtCraft** | `storytold/artcraft` | Creative suite for artists and makers (~48 MB) | ✅ `artcraft-*-linux-x86_64.deb` |
| **RustyFiles** | `gelenmedya/rustyfiles` | Rust file manager (tabs, dual pane, GPU) | ⚠️ upstream publishes Windows/macOS builds only today; the entry reports the missing Linux asset instead of failing |

The manager always resolves the repository *latest release* via the
GitHub API, shows download progress (yad), installs with
`apt-get install ./file.deb` (after an `apt-get update`) or extracts the
tarball to `/usr/local`, and reflects the state in the "Status" column.

When RustyFiles ships a Linux build, installing it will also register it
as the default file manager automatically
(`xdg-mime default rustyfiles.desktop inode/directory`).

## 12.3 Carsai AI — the AI hub (online + offline)

`carsai-ai` (**"Carsai AI"** menu launcher) unifies the two AI modes
requested for the system:

**Online — providers via API.** Any OpenAI-compatible endpoint
(`chat/completions`):

| Provider | Default URL |
| --- | --- |
| OpenAI | `https://api.openai.com/v1/chat/completions` |
| OpenRouter | `https://openrouter.ai/api/v1/chat/completions` |
| Groq | `https://api.groq.com/openai/v1/chat/completions` |
| Google Gemini | `https://generativelanguage.googleapis.com/v1beta/openai/chat/completions` |
| Custom / self-hosted | any OpenAI-compatible URL |

```console
$ carsai-ai setup            # yad form: URL, API key, model
$ carsai-ai chat "summarize the Mozambican constitution in 5 points"
$ carsai-ai status
```

The configuration is stored in `~/.config/carsai/ai.conf` with `0600`
permissions (the API key never leaves the PC; requests go straight from
the user to the provider, no Carsai OS middleman).

**Offline — local models via Ollama.** For PCs with less than 8 GB of
RAM the goal is small models:

```console
$ carsai-ai offline install            # install the engine (app store)
$ carsai-ai offline pull gemma2:2b     # download the model
$ carsai-ai offline run gemma2:2b      # chat in the terminal
$ carsai-ai offline list
```

Light model suggestions: `gemma2:2b`, `qwen2.5:3b`, `phi3:mini`,
`llama3.2:3b`. The engine installs on demand ("IA offline" toggle in the
assistant or `carsai-ai offline install`) because the Ollama release is
~1.6 GB — there is no point spending ISO space on an engine that 2 GB
RAM machines may not be able to use anyway.

## 12.4 Integration with the install assistant

The assistant (chapter 09) now offers three new optional toggles,
pre-unchecked and applied at first login by `carsai-setup` through the
app store:

| Assistant toggle | `features.json` key | First-boot action |
| --- | --- | --- |
| Offline AI (Ollama) | `ai_offline` | `carsai-appstore --install ollama --quiet` |
| OpenCode (AI coding) | `opencode` | `carsai-appstore --install opencode --quiet` |
| ArtCraft (creative) | `artcraft` | `carsai-appstore --install artcraft --quiet` |

The "Office" toggle is gone: LibreOffice moved inside the ISO because it
is a vital tool, not an extra.

## 12.5 Known limitations

- **RustyFiles**: no Linux build published upstream as of this release.
  The entry exists in the app store and reports the status clearly; the
  system file manager remains Thunar. A community port
  (`osvaldodelcompare-rgb/rustyfiles-linux`) exists but publishes no
  releases yet.
- **Ollama**: engine + model take ~3 GB of disk; 2 GB RAM machines
  should stick to the online mode.
- **Unauthenticated GitHub API**: 60 requests/hour per IP — enough for
  personal use; the app store shows a clear error when the limit is hit.
