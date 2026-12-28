# Maintenance and recovery

Part of the [omarchy-config README](../README.md).

## Maintenance

Use Omarchy's supported whole-system workflow:

```bash
omarchy update
```

Do not replace it with an ad hoc raw `pacman -Syu` workflow. Omarchy owns its package coordination, migrations, snapshots, and restart handling.

Omarchy attempts to create a Snapper snapshot before updating. An update can proceed
after a snapshot warning. Check the recovery entries after an update, especially on Edge.
On the systemd-boot setup, the list command shows published entries.

```bash
omarchy-boot-backend --managed
omarchy snapshot list
```

For repository changes, keep the review loop short and explicit:

```text
inspect → establish ownership → edit → diff → validate → test → review
```

```bash
git status --short --branch
git --no-pager diff
git diff --check
```

Commit or push only after the intended change set has been reviewed.

### Review a setup-script change

Use this prompt for a focused review from an agent session in the repository:

> Review the current Git diff for changes to `scripts/setup/` and their related config, tests,
> and docs. Read the repo instructions. Check for writes through live symlinks, preservation of
> existing user files, safe repeat runs, and failure before side effects when a prerequisite is
> missing or a target conflicts. Check that the restore docs match the behavior. Run relevant
> checks in temporary fixtures. Report findings with the file, line, trigger, and consequence,
> then list checks run and any gaps. Keep the review read-only on the host and in the working tree.

## Command reference

### Check the workstation

Run these checks in the desktop session to reach the system and user service managers.

```bash
systemctl --failed --no-pager
systemctl --user --failed --no-pager
systemctl is-active nix-daemon.service docker.socket snapper-cleanup.timer ufw.service
pacman -Qm
pacman -Qdtq
```

The unit check reflects the optional features enabled on this workstation. A foreign package
or an orphan listing is an inventory result. Review why each package is present before removing it.

### Repository

```bash
cd ~/omarchy-config
git status --short --branch
git --no-pager diff
git --no-pager diff --cached
git log --oneline -10
```

### Hyprland

Before editing, trace the imports from `~/.config/hypr/hyprland.lua` and use syntax supported by
the installed Hyprland and Omarchy Lua layer. Put hardware overrides in the existing
`hypr.personal` module. Verify advertised modes, EDID, and input names before hard-coding settings.
Keep serial numbers and other private device identifiers out of reports.

Put specific monitor rules after a generic fallback when needed for precedence. Use a per-device
input override when changing one device. Preserve unrelated devices, VRR, HDR, color depth, mode,
scale, and transform.

Inspect the current state:

```bash
hyprctl monitors -j
hyprctl devices -j
hyprctl configerrors
```

After an authorized live change, reload, check for errors, and inspect the relevant IPC state:

```bash
hyprctl reload
hyprctl configerrors
```

If the desktop session is unavailable, report the live checks as pending. The user still needs
to verify monitor stability and refresh rate, sleep and wake, and pointer feel on the hardware.

### Compare Quickshell preferences

Omarchy edits the live copies of `shell.json` and `shell.toml`. From the configuration
checkout, review differences before copying back preferences you want to keep.

```bash
omarchy theme current
omarchy plugin list
diff -u dotfiles/omarchy/.config/omarchy/shell.json ~/.config/omarchy/shell.json
diff -u dotfiles/omarchy/.config/omarchy/shell.toml ~/.config/omarchy/shell.toml
```

Keep portable layout, appearance, and idle changes. Review plugin settings for local paths,
identifiers, or credentials before adding changes to the public repo. Omarchy may write back
to linked files such as the Hyprland bindings when integrations run. Review the live checkout
after using Flea's default or picker setup.

### Reload Ghostty

```bash
ghostty +validate-config
ghostty +show-config
omarchy restart terminal
```

The Omarchy restart command reloads supported running terminal emulators, not only Ghostty.

### Check containers

```bash
podman info --format '{{.Host.Security.Rootless}}'
podman ps
distrobox list
```

### Check Nix

```bash
nix --version
nix config show | rg '^(experimental-features|trusted-users|build-users-group) ='
systemctl status nix-daemon.service
node -p 'process.execPath'
node --version
```

### Update the pinned Nix tools

[The Nixpkgs pin](../nix/nixpkgs-tools.ref) fixes the archive URL and its Nix content hash.
To update it, use a reviewed Nixpkgs archive with a `narHash` and try all four packages
in a temporary profile first.

```bash
read -r tools_ref < nix/nixpkgs-tools.ref
test_profile="$(mktemp -d)/profile"
nix profile add --profile "$test_profile" \
  "$tools_ref#nix-direnv" "$tools_ref#nixfmt" "$tools_ref#nixd" "$tools_ref#nix-output-monitor"
nix profile list --profile "$test_profile"
"$test_profile/bin/nixfmt" --version
"$test_profile/bin/nixd" --version
"$test_profile/bin/nom" --version
test -r "$test_profile/share/nix-direnv/direnvrc"
```

The setup script reuses existing entries that resolve to the pin, including entries
originally added through the Nixpkgs registry. It stops before installing anything if a
tool's profile entry differs. To replace a conflicting entry or convert an older registry
entry to the pinned source, use `nix profile list` to identify its name and
`nix profile history` to record the current generation. Remove only the reviewed tool
entries with `nix profile remove NAME`, then run `./scripts/setup/nix-tools.sh`.
If activation fails, restore the recorded generation with `nix profile rollback --to NUMBER`.
Keep the previous generation until you have checked a project shell and reloaded VS Code.

## Recovery

Recovery has three separate layers:

| Layer | Protects | Does not replace |
| --- | --- | --- |
| Git history | Personal configuration source and reviewable changes | A bootable system snapshot or personal-data backup |
| Omarchy-managed Snapper snapshots | Root filesystem recovery around system updates | Repository history or personal-data backup |
| Backups | Documents, profiles, databases, credentials, and other mutable personal data | Git history or system snapshots |

Snapper is configured for the root filesystem. Home is a separate Btrfs subvolume on this
workstation. A root rollback leaves home at its newer state, while `/nix/store` can go back
with root. If newer profile entries stop resolving after rollback, check the profile and
recreate the tools from the repository pin or use a retained generation whose store paths
still exist.

This repository captures the portable settings and app choices needed for a fresh install.
Browser profiles, application databases, Distrobox contents, documents, media, and private
configuration can be kept separately if you want to recover them.

### Secure Boot

Omarchy manages systemd-boot and the signed boot files on this workstation. Use the
read-only status check to verify firmware enforcement, TPM measurements, and the loader
and kernel signatures. Run it from a terminal with administrator access.

```bash
sudo omarchy boot secure status
```

Review any failed checks using the [Omarchy Secure Boot manual](https://omarchy.org/manual/security/#secure-boot).
Older snapshots may be incompatible with Secure Boot. Check the documented recovery
procedure before changing firmware settings, keys, or the bootloader.
