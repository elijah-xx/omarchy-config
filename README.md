# omarchy-config

[![CI](https://github.com/elijah-xx/omarchy-config/actions/workflows/check.yml/badge.svg)](https://github.com/elijah-xx/omarchy-config/actions/workflows/check.yml)

Desktop configuration and restore scripts for Omarchy Edge. The repository captures a Hyprland and Quickshell setup, selected applications, and an optional development environment. Arch and Omarchy handle system packages, desktop defaults, and updates.

[Restore guide](docs/restore.md) · [Package inventory](packages/README.md) · [Maintenance guide](docs/maintenance.md)

![Vantablack desktop with a Quickshell top bar and Ghostty showing sample terminal text](docs/images/vantablack-desktop.png)

*Vantablack demo session on Hyprland.*

## Configuration

| Area | Included |
| --- | --- |
| Desktop | [Vantablack theme and Quickshell preferences](docs/restore.md#omarchy-desktop), [Hyprland overrides](dotfiles/hypr/.config/hypr/), [Vicinae launcher](docs/restore.md#launchers-and-dictation), and [application defaults](docs/restore.md#application-defaults) |
| Terminal and editor | [Ghostty](dotfiles/ghostty/.config/ghostty/overrides.conf), [Starship](dotfiles/starship/.config/starship.toml), and [Nano](dotfiles/nano/.config/nano/nanorc) |
| Development | [Git preferences](scripts/setup/git.sh), [pinned Nix tools and direnv](packages/README.md#nix), and [rootless Podman with Distrobox](packages/README.md#containers) |

## Installation and restore

Start with an initialized Omarchy Edge installation. Keep the checkout in a stable location because some setup scripts link files from it into your home directory.

```bash
git clone https://github.com/elijah-xx/omarchy-config.git ~/omarchy-config
cd ~/omarchy-config
```

Follow the [restore order](docs/restore.md#restore-order) for a full setup, or use the [script reference](docs/restore.md#script-reference) to apply individual components. If a script reports a configuration conflict, review and merge the existing settings before continuing.

## Maintenance

The [maintenance guide](docs/maintenance.md) covers updates, configuration checks, and recovery. The [CI workflow](.github/workflows/check.yml) runs Bash syntax checks, ShellCheck, and setup tests with temporary home directories.

Keep machine-specific hardware settings, personal agent instructions, credentials, and application data outside this public repository.

## License

[MIT](LICENSE)
