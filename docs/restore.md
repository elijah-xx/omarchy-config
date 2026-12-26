# Setup and restoration

Part of the [omarchy-config README](../README.md).

Start with Omarchy installed and initialized for your user. Restore personal data, profiles, and credentials from your own backups.

Clone the repository into a directory you can keep in place.

## Review before applying

Read the scripts you intend to run and check the checkout:

```bash
git status --short --branch
git --no-pager diff
```

Before applying these settings:

- Set your Git name and email separately if needed. The setup script preserves your identity.
- Review the Hyprland shortcuts and the fullscreen VRR setting before applying them.
- Preserve any existing configuration you want to keep. Scripts reject many conflicting files; resolve the conflict instead of deleting your configuration to make setup pass.
- Keep the checkout in place after setup. Several live configurations are symlinks into it, so editing or updating tracked dotfiles can affect the desktop.

## Restore order

On a fresh Omarchy install, run the desktop steps in order. Review each script and read its output before moving on. Containers and Nix are optional.

| Step | Action | Needs | Notes |
| --- | --- | --- | --- |
| 1 | `./scripts/setup/apps.sh` | Authentication prompts | Installs the applications in [`packages/README.md`](../packages/README.md) and deploys the Ghostty, Nano, and Starship configuration. Some installers open the app or ask a question when they finish. Select the [coding agent default](#coding-agent-default) after installation. |
| 2 | `./scripts/setup/git.sh` | `~/.config/git/config` from Omarchy | Applies Git workflow preferences and preserves your identity. |
| 3 | [Set up the launchers and disable dictation](#launchers-and-dictation), then run `./scripts/setup/hyprland.sh` | A running Omarchy desktop and `~/.config/hypr/hyprland.lua` | Review the bindings and VRR setting first. The script can adopt untouched stock bindings. Review and merge any existing custom bindings before deploying. |
| 4 | `flea --default` | Steps 1 and 3. Run inside the desktop session | Close open file dialogs first. Sets Flea as the folder handler and portal chooser, and writes its keybindings. See [Flea](../README.md#flea). |
| 5 | `./scripts/setup/containers.sh` | Authentication prompts | Installs Podman and Distrobox and verifies rootless Podman. Docker stays as Omarchy installed it. |
| 6 | `./scripts/setup/nix.sh`, then `./scripts/setup/nix-tools.sh` | `sudo`; VS Code from step 1, Python, and `jq` | Run `nix.sh` yourself. `nix-tools.sh` must come after it. Open a new terminal and reload VS Code afterward. |

After setup, run the checks for the components you applied.

```bash
git status --short --branch
hyprctl configerrors
podman info --format '{{.Host.Security.Rootless}}'
nix --version
```

Steps that no script covers:

- Check monitor refresh rate, pointer feel, and sleep and wake on your hardware after desktop changes.

## Launchers and dictation

From the regular Omarchy desktop, install and enable oma-cast before deploying the Hyprland
bindings. Run `omarchy plugin add https://github.com/typecraft-dev/oma-cast --enable` on a fresh
install. If the plugin is already installed, run `omarchy plugin enable typecraft.omacast`.
The repository supplies the shortcuts.

Run `omarchy default dictation` to check the selected backend. If it reports `superwhisper`
or `voxtype`, stop that service and back up the backend selection. This keeps the installed
package and its application settings available.

```bash
backend=$(omarchy default dictation 2>/dev/null)
case "$backend" in
  superwhisper|voxtype)
    if systemctl --user disable --now "$backend.service"; then
      backup_root="${XDG_STATE_HOME:-$HOME/.local/state}"
      mkdir -p -- "$backup_root" &&
        backup=$(mktemp -d "$backup_root/omarchy-dictation.XXXXXX") &&
        mv -- "${XDG_CONFIG_HOME:-$HOME/.config}/omarchy/defaults/dictation" "$backup/"
    fi
    ;;
esac
```

After running `./scripts/setup/hyprland.sh`, run `hyprctl reload` and `hyprctl configerrors`.
Verify that **Super+Space** opens oma-cast, **Alt+Space** opens the Omarchy menu, and holding
**Right Alt** no longer starts dictation. In Tiny mode, use **Super+Alt+Space** for the Tiny
launcher because Tiny runs without the Omarchy shell.

## Coding agent default

After installing the apps, run `omarchy default agent` to see the current selection. If it differs, run
`omarchy default agent codex` to select and open Codex. Sign in if prompted. Omarchy's
**Super+Shift+A** shortcut opens ChatGPT on the web. The desktop app is available separately in the app launcher.

## Secure Boot

Use the [Omarchy Secure Boot manual](https://omarchy.org/manual/security/#secure-boot) for setup and recovery. The scripts in this repository leave boot configuration to Omarchy.

## Script reference

All scripts below live in [`scripts/setup/`](../scripts/setup/).

| Script | Responsibility | Important prerequisite or effect |
| --- | --- | --- |
| `apps.sh` | Installs selected applications; deploys Ghostty, Nano, and Starship configuration; selects Ghostty | Checks config conflicts before installing packages, initializes Ghostty with Omarchy's terminal installer, and adopts Starship config that matches the packaged copy. |
| `git.sh` | Sets Git workflow preferences | Requires `~/.config/git/config` and preserves unrelated settings |
| `hyprland.sh` | Deploys personal Hyprland bindings, the Lua module, and guarded import | Requires Omarchy's user Hyprland entrypoint; monitor/input behavior needs physical verification |
| `containers.sh` | Installs Podman and Distrobox, verifies rootless Podman, and deploys the backend choice | Requires a working user session and container runtime state |
| `nix.sh` | Installs Nix, enables modern CLI features, and manages the daemon | Uses `sudo` for `/etc/nix/nix.conf` and the system service |
| `nix-tools.sh` | Installs Nix helpers and configures Bash and VS Code | Run after `nix.sh` and installing VS Code; requires Python and jq; preserves unrelated editor settings |

The scripts are designed to be rerunnable, but they are not transactions: a later failure can leave earlier package installations or configuration changes in place. Read the error, resolve its cause, and rerun only the affected script. Existing dotfiles are adopted only under specific checks or rejected when they conflict.
