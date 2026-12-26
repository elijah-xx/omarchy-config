# Package ownership

This directory records deliberate software choices that extend the stock Omarchy installation.

Package versions are not pinned here. Omarchy / Arch remains responsible for normal system and package updates.

## Desktop applications

| Application | Package | Owner | Installation |
| --- | --- | --- | --- |
| Spotify | `spotify` | Omarchy | `omarchy pkg add spotify` |
| VS Code | `visual-studio-code-bin` | Omarchy | `omarchy install editor vscode` |
| Firefox | `firefox` | Omarchy / Arch | `omarchy install browser firefox` |
| Brave | `brave-bin` | Omarchy / AUR | `omarchy install browser brave` |
| Ghostty | `ghostty` | Omarchy / Arch | `omarchy install terminal ghostty` |
| Vesktop | `vesktop-bin` | AUR | `omarchy pkg aur add vesktop-bin` |
| Flea | `flea` | Omarchy | `omarchy pkg add flea`, then `flea --default` |
| Kdenlive | `kdenlive` | Arch | `omarchy pkg add kdenlive` |
| Flatpak, Flatseal | `flatpak`, `flatseal` | Arch | `omarchy pkg add flatpak flatseal` |

## AI and gaming

| Application | Package | Owner | Installation |
| --- | --- | --- | --- |
| Claude desktop | `claude-desktop` | Omarchy | `omarchy install ai claude` |
| ChatGPT / Codex desktop | `openai-codex-desktop` | Omarchy | `omarchy install ai chatgpt` |
| Codex CLI | `openai-codex` | Omarchy | `omarchy install ai cli codex` |
| Orca | `stably-orca-bin` | AUR | `omarchy pkg aur add stably-orca-bin` |
| Steam | `steam` | Omarchy / Arch | `omarchy install gaming steam` (also installs matching 32-bit graphics drivers) |
| Moonlight | `moonlight-qt` | Arch | `omarchy pkg add moonlight-qt` |

`scripts/setup/apps.sh` installs everything in these tables that is missing. The Claude, ChatGPT, and Steam installers open the app when they finish. No Flatpak applications are currently installed; Flatpak and Flatseal are kept for occasional Flathub apps.

Obsidian is already provided by the current Omarchy installation and does not require a separate personal installation rule.

[Flea](https://github.com/thisisgm/flea) is the preferred file manager; Folio remains installed. `scripts/setup/apps.sh` installs Flea, which `omarchy update` keeps current. After setup, `flea --default` sets it as the folder handler, registers the FileManager1 service, selects Flea for portal file dialogs, and adds marked keybinding and picker rules to the repo-owned Hyprland bindings. Run `flea --default off` to undo that integration, then restore Folio with `xdg-mime default folio.desktop inode/directory`. Flea's settings and history remain outside Git.

Chromium remains installed as the stock Omarchy browser. Firefox is installed alongside it.

Foot remains installed as the stock Omarchy terminal. Ghostty is currently the preferred terminal.

Personal Ghostty preferences are stored under `dotfiles/ghostty/`. `scripts/setup/apps.sh` links the override into `~/.config/ghostty/` and includes it from the Omarchy-owned main configuration.

## Terminal tools

| Application | Package | Owner | Installation |
| --- | --- | --- | --- |
| Nano | `nano` | Omarchy / Arch | `omarchy pkg add nano` |
| ShellCheck | `shellcheck` | Omarchy / Arch | `omarchy pkg add shellcheck` |

ShellCheck checks shell scripts for likely bugs without executing them. `scripts/setup/apps.sh` installs it; run `shellcheck scripts/setup/*.sh` to check the setup scripts.

Nano is installed as a lightweight fallback terminal editor. It does not replace Neovim or VS Code and is not configured as the default editor.

Personal Nano preferences are stored under `dotfiles/nano/`. `scripts/setup/apps.sh` safely links the configuration into `~/.config/nano/nanorc`.

Starship remains provided and initialized by Omarchy. The deliberate personal prompt configuration under `dotfiles/starship/` preserves Omarchy's visual baseline while adding development context and a two-line prompt. `scripts/setup/apps.sh` adopts the stock `~/.config/starship.toml` only when it still matches Omarchy's packaged configuration, then links the repo-owned file in its place.

## Containers

| Tool | Package | Owner | Purpose |
| --- | --- | --- | --- |
| Docker | `docker` | Omarchy | Omarchy-owned container functionality |
| Podman | `podman` | Omarchy / Arch | Personal rootless OCI containers |
| Distrobox | `distrobox` | Omarchy / Arch | Conventional Linux userspaces using rootless Podman |

Docker remains under Omarchy ownership and is not replaced by Podman.

Distrobox is explicitly configured to use Podman through the tracked configuration under `dotfiles/distrobox/`.

## Nix

Nix is installed as the Arch package `nix` and used only as an additional development and tooling layer.

Its system integration is reproduced by `scripts/setup/nix.sh`.

Nix does not own the operating system or normal desktop applications.

## Mise

| Tool | Package | Owner | Purpose |
| --- | --- | --- | --- |
| mise | `mise-bin` | Omarchy | Manages development tools declared in Omarchy's Mise configuration |

Omarchy declares these tools in `/etc/mise/conf.d/omarchy-tools.toml` (from the `omarchy-settings` package). Mise keeps old versions of each tool, so `~/.local/share/mise` grows over time. Omarchy's curated Codex CLI package receives updates through `omarchy update`.

This repository does not track a personal Mise configuration. `~/.config/mise/config.toml` currently holds only a `[settings.upgrade]` table, and Omarchy's system file takes precedence for tools.

Mise and Nix have separate jobs:

- Mise provides the stock Omarchy tools and global runtimes. Change them through Omarchy, not here.
- Nix provides per-project flake environments and the Nix profile tools listed in the Nix section of the [README](../README.md#nix).
- Do not declare the same runtime for one project in both. Pick one owner for that project.
