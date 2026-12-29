# Package ownership

This directory records deliberate software choices that extend the stock Omarchy installation.

Omarchy and Arch supply current native package versions. The separate [Nix tools pin](../nix/nixpkgs-tools.ref) covers the four Nix utilities.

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
| Vicinae | `vicinae-bin` | AUR | [Launcher setup](../docs/restore.md#launchers-and-dictation) |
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

Firefox is the preferred browser. Chromium remains available as part of Omarchy, and Brave is an optional browser already listed above. Use `omarchy default browser` to check the selection. The XDG handler can show `omarchy-browser.desktop` because Omarchy routes it to the selected browser.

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

## Shell plugins

The [desktop restore guide](../docs/restore.md#omarchy-desktop) covers the optional components
of the saved Quickshell layout. Omaplug and Radio Atlas provide bar widgets. Flea provides the
shelf, and the optional Voxtype package provides its settings panel.
The apps script covers Flea itself. The plugin installations and their mutable data remain separate.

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

The [Nix tools pin](../nix/nixpkgs-tools.ref) fixes the Nixpkgs archive and its hash for
`nix-direnv`, `nixfmt`, `nixd`, and `nix-output-monitor`. Project flakes own their own
inputs. Arch and Omarchy still own the operating system and normal desktop applications.

## Mise

| Tool | Package | Owner | Purpose |
| --- | --- | --- | --- |
| mise | `mise-bin` | Omarchy | Optional manager for user and project runtimes |

Current Omarchy Edge leaves `/etc/mise/conf.d/omarchy-tools.toml` in place for migrations
and declares no tools there. Use Omarchy's **Install → Development** menu for native
development packages. Omarchy's packaged Codex CLI updates through `omarchy update`.

Mise settings in `~/.config/mise/config.toml` are personal. This repository leaves them
in place on restore and does not recreate them on a fresh install.

### Node.js

- Keep Arch's `nodejs` for system dependencies and use it as the default in general-purpose
  shells unless you have a reason to pin an interactive version.
- Use a project's runtime declaration when it needs a specific Node version.
  For a project already using a Nix flake, declare Node there. For a project already using
  Mise, use its project-level Mise configuration.
- A Mise shim can be first on Bash's PATH even when it runs Arch's Node. Use
  `node -p 'process.execPath'` and `node --version` outside and inside a project to check
  the executable and version. Keep global Mise settings free of a Node pin when Arch is
  the intended default.
