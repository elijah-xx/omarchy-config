# Setup and restoration

Part of the [omarchy-config README](../README.md).

Start with Omarchy installed and initialized for your user. Restore any personal files and app data you kept separately. Sign in through each application's own interface.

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
| 1 | `./scripts/setup/apps.sh` | Authentication prompts | Installs the listed applications and deploys Ghostty, Nano, and Starship settings. Some installers open the app or prompt. Review the [application defaults](#application-defaults) and [coding agent default](#coding-agent-default) afterward. |
| 2 | `./scripts/setup/git.sh` | `~/.config/git/config` from Omarchy | Applies Git workflow preferences and preserves your identity. |
| 3 | [Restore the Omarchy desktop](#omarchy-desktop), set up [Vicinae and dictation](#launchers-and-dictation), then run `./scripts/setup/hyprland.sh` | A running Omarchy desktop, `jq`, and `~/.config/hypr/hyprland.lua` | Restore any [private Hyprland module](#private-hyprland-settings) before running the Hyprland script. Review and merge any existing custom bindings first. |
| 4 | `flea --default` | Steps 1 and 3. Run inside the desktop session | Close open file dialogs first. Sets Flea as the folder handler and portal chooser, and writes its keybindings. See the [package guide](../packages/README.md#desktop-applications). |
| 5 | `./scripts/setup/containers.sh` | Authentication prompts | Installs Podman and Distrobox and verifies rootless Podman. Docker stays as Omarchy installed it. |
| 6 | `./scripts/setup/nix.sh`, then `./scripts/setup/nix-tools.sh` | `sudo`; VS Code from step 1, Python, and `jq` | Run `nix.sh` yourself. `nix-tools.sh` uses the repository's Nixpkgs pin. Review any existing profile conflicts using the [maintenance guide](maintenance.md#update-the-pinned-nix-tools). Open a new terminal and reload VS Code afterward. |

After setup, run the checks for the components you applied.

```bash
git status --short --branch
hyprctl configerrors
podman info --format '{{.Host.Security.Rootless}}'
nix --version
```

Steps that no script covers:

- Check monitor refresh rate, pointer feel, and sleep and wake on your hardware after desktop changes.

## Omarchy desktop

Run `./scripts/setup/omarchy-desktop.sh` on the regular Omarchy desktop. It restores the
Vantablack theme, Quickshell bar and dock, idle timeouts, and font size. It copies
`shell.json` and `shell.toml` into `~/.config/omarchy/` so changes made in Omarchy's UI
stay local. If an existing file differs from the saved preferences and the installed
default, review and merge it before restoring.

The saved bar refers to optional plugins. After restoring the shell files, install missing
Omaplug and Radio Atlas plugins from the original sources. Review each plugin and decline
the prompt to enable it at a different bar position if the saved layout already places it.

```bash
omarchy plugin add https://github.com/fross100/omaplug.git
omarchy plugin add https://github.com/AksharP5/omarchy-radio-atlas.git
```

In Flea, enable **Settings → Plugins → Shelf**. The optional Voxtype settings panel
requires the Voxtype plugin shipped with `voxtype-bin`. The saved shell config references
it independently of which dictation backend is active. Check the theme with
`omarchy theme current` and confirm the bar, dock, and installed widgets in the desktop
session. Theme choice and shell preferences live here. Plugin code, generated theme
files, wallpapers, shelf contents, and application state stay outside Git.

The saved layout uses a transparent top bar and a hidden dock. The screensaver starts
after 150 seconds and the desktop locks after 300 seconds.

## Private Hyprland settings

To restore machine-specific monitor and input settings, place your private module at
`~/.local/share/omarchy-config-private/live/dotfiles/hypr/.config/hypr/personal.lua`
before running `hyprland.sh`. The script links it if no module is deployed and preserves
an existing link to it. On a machine without private settings, the script can deploy the
repository's portable fullscreen VRR module. It preserves an existing link to that
module too. An unrelated or broken link still stops setup for review.

## Launchers and dictation

From the regular Omarchy desktop, install Vicinae and enable its user service before deploying
the Hyprland bindings. The service starts Vicinae now and on future graphical logins.

```bash
omarchy pkg aur add vicinae-bin &&
  systemctl --user enable --now vicinae.service
```

The AUR package grants its optional snippet helper permission to bypass standard file access
checks so it can access input devices. See the upstream
[Linux installation](https://docs.vicinae.com/install/linux#package-repositories) and
[Hyprland Lua quickstart](https://docs.vicinae.com/quickstart/hyprland-lua).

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
Verify that **Super+Space** toggles Vicinae, **Alt+Space** opens the Omarchy menu, and holding
**Right Alt** no longer starts dictation. In Tiny mode, use **Super+Alt+Space** for the Tiny
launcher because Tiny runs without the Omarchy shell.

## Coding agent default

After installing the apps, run `omarchy default agent` to see the current selection. If it differs, run
`omarchy default agent codex` to select and open Codex. Sign in if prompted. Omarchy's
**Super+Shift+A** shortcut opens ChatGPT on the web. The desktop app is available separately in the app launcher.

Keep repository instructions in `AGENTS.md`. Restore any personal agent instructions
separately. Keep their contents, account settings, sessions, and credentials outside
the public repository.

## Application defaults

Check the browser, terminal, and file manager from the desktop session.

```bash
omarchy default browser
omarchy default terminal
xdg-mime query default inode/directory
```

The intended defaults are Firefox, Ghostty, and Flea. If needed, select Firefox
with `omarchy default browser firefox` after installing the apps. The apps script
selects Ghostty, and step 4 enables Flea's folder handler and portal integration.

## Secure Boot

Use the [Omarchy Secure Boot manual](https://omarchy.org/manual/security/#secure-boot) for setup and recovery. The scripts in this repository leave boot configuration to Omarchy.

## Script reference

All scripts below live in [`scripts/setup/`](../scripts/setup/).

| Script | Responsibility | Important prerequisite or effect |
| --- | --- | --- |
| `apps.sh` | Installs selected applications; deploys Ghostty, Nano, and Starship configuration; selects Ghostty | Checks config conflicts before installing packages, initializes Ghostty with Omarchy's terminal installer, and adopts Starship config that matches the packaged copy. |
| `git.sh` | Sets Git workflow preferences | Requires `~/.config/git/config` and preserves unrelated settings |
| `omarchy-desktop.sh` | Restores Vantablack and portable Quickshell preferences | Requires an initialized Omarchy desktop and `jq`. Copies settings into place and rejects conflicting files. |
| `hyprland.sh` | Deploys personal Hyprland bindings and ensures the personal module is imported | Uses the restored private hardware module when available. Monitor and input behavior need physical verification. |
| `containers.sh` | Installs Podman and Distrobox, verifies rootless Podman, and deploys the backend choice | Requires a working user session and container runtime state |
| `nix.sh` | Installs Nix, enables modern CLI features, and manages the daemon | Uses `sudo` for `/etc/nix/nix.conf` and the system service |
| `nix-tools.sh` | Installs Nix helpers and configures Bash and VS Code | Run after `nix.sh` and installing VS Code; requires Python and jq; preserves unrelated editor settings |

The scripts are designed to be rerunnable, but they are not transactions: a later failure can leave earlier package installations or configuration changes in place. Read the error, resolve its cause, and rerun only the affected script. Existing dotfiles are adopted only under specific checks or rejected when they conflict.
