# omarchy-config

**My Omarchy Edge desktop, one dotfile at a time.**

I use oma-cast to launch apps, Flea to browse files, and Ghostty as my terminal. The setup runs on Hyprland with Quickshell. I keep Omarchy's system defaults and use this repo to share the settings I add on top.

[Desktop shortcuts](#desktop-workflow) · [Browse the dotfiles](#what-is-included) · [Set up a machine](#getting-started) · [Package list](packages/README.md)

## Desktop workflow

| Shortcut | Opens |
| --- | --- |
| **Super + Space** | oma-cast |
| **Alt + Space** | Omarchy menu |
| **Super + Alt + Space** | Tiny launcher, in Tiny mode |

Install the oma-cast plugin before applying the bindings. The [launcher setup guide](docs/restore.md#launchers-and-dictation) also covers the dictation settings.

### Flea

The apps script installs [Flea](https://github.com/thisisgm/flea). After setting up the apps and Hyprland, close open file dialogs and run `flea --default` from the desktop session to use Flea for folders and portal file dialogs. Flea can update the linked Hyprland bindings, so check `git diff` and `hyprctl configerrors` afterward.

To switch back to Folio, run `flea --default off` and then `xdg-mime default folio.desktop inode/directory`.

## What is included

| If you want to… | Start here |
| --- | --- |
| See what the desktop shortcuts run | [Hyprland bindings](dotfiles/hypr/.config/hypr/bindings.lua) |
| Use variable refresh rate in fullscreen | [Hyprland override](dotfiles/hypr/.config/hypr/personal.lua) |
| Tune scrolling and copy on select | [Ghostty overrides](dotfiles/ghostty/.config/ghostty/overrides.conf) |
| Show the working directory and Git state above the command line | [Two-line Starship prompt](dotfiles/starship/.config/starship.toml) |
| Use a terminal editor with four-space indentation | [Nano settings](dotfiles/nano/.config/nano/nanorc) |
| Default to `main`, prune stale remote branches on fetch, and allow fast-forward pulls only | [Git setup script](scripts/setup/git.sh). It preserves your Git identity. |

## Getting started

**Copy one setting.** Open a file in the table and review the parts you want to use. Check the [script reference](docs/restore.md#script-reference) before running a setup script.

**Apply the desktop setup.** Start with Omarchy installed and initialized for your user. Clone into a location you can keep in place, because several setup scripts link files from the checkout into your home directory.

```bash
git clone https://github.com/elijah-xx/omarchy-config.git ~/omarchy-config
cd ~/omarchy-config
```

Follow the [restore order](docs/restore.md#restore-order). Read each script before running it and review any reported conflicts with your existing configuration. In particular, keep any custom `~/.config/hypr/personal.lua` you want to continue using. The Hyprland installer stops if that file already exists outside its management.

Keep hardware-specific overrides and application data in your local configuration and backups. The tracked Hyprland override sets fullscreen VRR for anyone who chooses to use it.

## Optional development tools

### Containers

[containers.sh](scripts/setup/containers.sh) installs Podman and Distrobox and checks that Podman runs rootless. The [Distrobox config](dotfiles/distrobox/.config/distrobox/distrobox.conf) selects Podman. Omarchy continues to manage Docker.

### Nix

[nix.sh](scripts/setup/nix.sh) configures the Arch Nix package, enables flakes, and starts the Nix daemon. [nix-tools.sh](scripts/setup/nix-tools.sh) adds direnv, nix-direnv, nixfmt, nixd, and nix-output-monitor, plus the Bash hook and Nix IDE configuration for VS Code.

Review a project's `.envrc` before running `direnv allow`. The [package notes](packages/README.md#nix) describe how Nix and Omarchy's Mise tooling fit together.

## Maintenance and recovery

The [Check workflow](.github/workflows/check.yml) runs Bash syntax checks, ShellCheck, and setup tests with temporary home directories. The [maintenance guide](docs/maintenance.md) covers verification after changes and what to recover from Git, Snapper, or a separate backup.

## License

[MIT](LICENSE)
