# omarchy-config

Portable desktop preferences, app choices, and setup scripts for Omarchy Edge. The setup includes the Vantablack theme, a customized Quickshell bar, oma-cast as the launcher, Flea for files, Ghostty for the terminal, and Firefox as the default browser. Omarchy and Arch manage the base system and updates.

## Start here

**Copy a setting.** Use the links below to find the files you want. Review the [script reference](docs/restore.md#script-reference) before running setup scripts.

**Restore on a fresh install.** Start with Omarchy installed and initialized. Clone into a location you can keep in place, because several setup scripts link files from the checkout into your home directory.

```bash
git clone https://github.com/elijah-xx/omarchy-config.git ~/omarchy-config
cd ~/omarchy-config
```

Follow the [restore order](docs/restore.md#restore-order). It covers apps, desktop defaults, shell plugins, and optional developer tools. Review existing settings if a script reports a conflict. The Hyprland setup can use a [private hardware module](docs/restore.md#private-hyprland-settings) you provide separately.

## What’s included

| Area | Configuration |
| --- | --- |
| Omarchy and Quickshell | [Vantablack, top bar, dock pins, font size, and idle timeouts](docs/restore.md#omarchy-desktop) |
| Hyprland | [Personal shortcuts](dotfiles/hypr/.config/hypr/bindings.lua) and a [portable fullscreen VRR override](dotfiles/hypr/.config/hypr/personal.lua) |
| Terminal | [Ghostty overrides](dotfiles/ghostty/.config/ghostty/overrides.conf) and a [two-line Starship prompt](dotfiles/starship/.config/starship.toml) |
| Editor and Git | [Nano settings](dotfiles/nano/.config/nano/nanorc) and [Git defaults that preserve your identity](scripts/setup/git.sh) |
| Apps | [Selected packages, their owners, and how to install them](packages/README.md) |

## Desktop shortcuts

| Shortcut | Opens |
| --- | --- |
| **Super + Space** | oma-cast |
| **Alt + Space** | Omarchy menu |
| **Super + Alt + Space** | Tiny launcher, in Tiny mode |
| **Super + Shift + F** | Flea |
| **Super + S** | Scratchpad |
| **Super + U** | Omarchy agent workspace |

The [desktop restore guide](docs/restore.md#omarchy-desktop) lists the plugins used by the layout. After applying the bindings, [enable Flea’s integration](docs/restore.md#restore-order) from the desktop session if you want it to handle folders and file dialogs.

## Optional developer tools

- **Nix** provides project environments and four [pinned workstation tools](nix/nixpkgs-tools.ref). The setup also configures direnv and Nix IDE in VS Code. Review a project's `.envrc` before allowing it. See [runtime ownership](packages/README.md#nodejs) and [how to update the Nix pin](docs/maintenance.md#update-the-pinned-nix-tools).
- **Containers** use rootless Podman and Distrobox for personal workloads. Omarchy manages Docker for its own features. See the [container setup](scripts/setup/containers.sh).

## Maintenance and recovery

The [maintenance guide](docs/maintenance.md) covers Omarchy updates, configuration checks, and recovery. The [Check workflow](.github/workflows/check.yml) runs Bash syntax checks, ShellCheck, and setup tests with temporary home directories.

This public repository contains portable settings and app choices. Keep machine-specific hardware settings, personal agent instructions, credentials, and application data separately.

## License

[MIT](LICENSE)
