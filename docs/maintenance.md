# Maintenance and recovery

Part of the [omarchy-config README](../README.md).

## Maintenance

Use Omarchy's supported whole-system workflow:

```bash
omarchy update
```

Do not replace it with an ad hoc raw `pacman -Syu` workflow. Omarchy owns its package coordination, migrations, snapshots, and restart handling.

Omarchy takes a Snapper snapshot before each update, named after the Omarchy version. Check that recent ones exist, especially on the Edge channel:

```bash
sudo snapper -c root list | tail -10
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
```

## Recovery

Recovery has three separate layers:

| Layer | Protects | Does not replace |
| --- | --- | --- |
| Git history | Personal configuration source and reviewable changes | A bootable system snapshot or personal-data backup |
| Omarchy-managed Snapper snapshots | Root filesystem recovery around system updates | Repository history or personal-data backup |
| Backups | Documents, profiles, databases, credentials, and other mutable personal data | Git history or system snapshots |

This repository does not currently configure personal-data backups. Browser profiles, application databases, Distrobox contents, container storage, documents, media, keys, and credentials must be protected separately where needed.

For boot recovery, see the [Omarchy Secure Boot manual](https://omarchy.org/manual/security/#secure-boot).
