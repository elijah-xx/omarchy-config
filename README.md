# omarchy-config

Dotfiles and setup scripts for an existing Omarchy installation. Browse a config you want to reuse or follow the restore guide to install the full setup.

[What is included](#what-is-included) · [Getting started](#getting-started) · [Package inventory](packages/README.md) · [Maintenance and recovery](docs/maintenance.md)

## What is included

The configuration targets Omarchy Edge with Hyprland and Quickshell. Omarchy manages the base system, desktop defaults, and updates. The setup scripts apply user configuration and install selected tools.

| Area | Configuration |
| --- | --- |
| Desktop | [Hyprland bindings](dotfiles/hypr/.config/hypr/bindings.lua) for oma-cast and Flea, plus [fullscreen VRR](dotfiles/hypr/.config/hypr/personal.lua) |
| Terminal | [Ghostty scrolling and clipboard settings](dotfiles/ghostty/.config/ghostty/overrides.conf), stock Bash, and a [two-line Starship prompt](dotfiles/starship/.config/starship.toml) |
| Editing and Git | [Nano defaults](dotfiles/nano/.config/nano/nanorc) and [Git workflow preferences](scripts/setup/git.sh) that preserve your name and email |
| Development | Optional [Nix and direnv tooling](#nix) and [rootless Podman with Distrobox](#containers) |

## Getting started

Start with an Omarchy installation that is already initialized for your user. Clone this repository and keep the checkout where you want it to live. Several setup scripts link files from the checkout into your home directory.

- **Reuse one setting.** Open [the dotfiles](dotfiles/) and review the setting you want. If it has an installer, check the [script reference](docs/restore.md#script-reference) for what it changes.
- **Restore the desktop setup.** Follow the [restore order](docs/restore.md#restore-order). It lists prerequisites, optional steps, and the changes that require authentication.
- **Before applying desktop settings.** Review the [Hyprland bindings](dotfiles/hypr/.config/hypr/bindings.lua) for shortcut conflicts and decide whether to use fullscreen VRR. Review your existing files before resolving any conflicts the scripts report.

## Desktop workflow

### Launchers and dictation

**Super+Space** opens oma-cast and **Alt+Space** opens the Omarchy menu. In Tiny mode, use **Super+Alt+Space** for the Tiny launcher. The [launcher setup](docs/restore.md#launchers-and-dictation) covers the plugin and the optional dictation changes.

### Flea

The apps script installs [Flea](https://github.com/thisisgm/flea). After setting up the applications and Hyprland, close open file dialogs and run `flea --default` in your desktop session to set it as the folder handler and portal chooser. The command can update the repo-linked bindings. Review `git diff` and check for Hyprland configuration errors afterward.

To restore Folio as the folder handler, run `flea --default off` and then `xdg-mime default folio.desktop inode/directory`.

## Development tools

### Containers

[containers.sh](scripts/setup/containers.sh) installs rootless Podman and Distrobox. [The Distrobox configuration](dotfiles/distrobox/.config/distrobox/distrobox.conf) selects Podman. Omarchy continues to manage Docker.

### Nix

[nix.sh](scripts/setup/nix.sh) configures the Arch Nix package, enables the daemon, and enables flakes. [nix-tools.sh](scripts/setup/nix-tools.sh) installs direnv, nix-direnv, nixfmt, nixd, and nix-output-monitor. It also integrates direnv with Bash and sets up the Nix IDE extension for VS Code.

For a flake project, review its `.envrc` before running `direnv allow`. The [package inventory](packages/README.md#nix) describes which tools come from Nix and where [Mise](packages/README.md#mise) fits.

## Maintenance and recovery

The [Check workflow](.github/workflows/check.yml) runs Bash syntax checks, ShellCheck, and setup tests. The tests use temporary home directories.

See the [maintenance guide](docs/maintenance.md) for checks after configuration changes and the role of Git, Snapper, and separate personal-data backups.

## License

[MIT](LICENSE)
