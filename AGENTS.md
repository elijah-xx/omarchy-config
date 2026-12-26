# Agent instructions

These rules apply in the omarchy-config checkout.
`CLAUDE.md` imports this file.

## Repository map

| Path | Notes |
| --- | --- |
| `dotfiles/<app>/` | Home-relative configuration. Setup scripts symlink these files into `~`. |
| `scripts/setup/*.sh` | One script per topic; `docs/restore.md` (Script reference) lists each script's effects and prerequisites, and its restore order says which run first. |
| `tests/*.sh` | Fixture tests for setup scripts that need isolated behavior checks. |
| `packages/README.md` | Package ownership, installation method, and intentional exclusions. |

## Live configuration and setup

- Run `git status --short --branch` and inspect local changes before editing. Check deployed targets
  with `ls -l` and resolve their symlinks. Editing a tracked file may immediately change the live
  configuration. Apps such as Flea can also write back through those links. Check the Git diff after
  running an integration that writes user config.
- Read setup scripts to determine their effects before running them. Package installers may prompt for
  authentication or open apps. The user runs `scripts/setup/nix.sh` because it changes
  `/etc/nix/nix.conf` and the Nix daemon. Omarchy owns boot and Secure Boot setup.

## Dotfiles and setup scripts

- Store deliberate configuration under `dotfiles/<app>/` with home-relative paths.
- Prefer supported includes and small override modules over copying whole stock configurations.
- Avoid adjacent cleanup, unrelated formatting, and broad rewrites. Prefer explicit configuration that is easy to remove later.
- Extend the responsible setup script when that is clearer than adding another script or framework.
- Bash setup scripts use `set -euo pipefail`, explicit repository/source/target paths, and quoted expansions.
  Verify required sources and parent configuration exist before writing. Check command semantics before relying on them.
- Repeated runs must be harmless. Avoid unnecessary installation, writes, reloads, and restarts.
  Check whether packages are installed when the installer does not already guarantee idempotency.
  Verify the intended end state, and preserve executable modes on scripts.
- Check all config targets before installing packages or writing files. Preserve custom files,
  unrelated symlinks, existing settings, and generated credential helpers. Adopt a regular file
  only if it matches a known stock or repository copy. Keep migrations specific to the old path
  or content the repository owned.
- Test repeat runs in a temporary fixture (see `tests/`), not by running a script twice on the real machine.

## Validation

Run the checks that apply to the change:

```bash
git diff --check || exit 1
for script in scripts/setup/*.sh tests/*.sh; do bash -n "$script" || exit 1; done
shellcheck scripts/setup/*.sh tests/*.sh || exit 1
for test in tests/*.sh; do bash "$test" || exit 1; done
```

- ShellCheck should pass cleanly. Report any finding; suppress one only with a commented reason
  on the line above, never just to get a pass.
  If ShellCheck is not installed, report that instead of skipping silently.
- Add a focused fixture under `tests/` for non-trivial setup logic. For setup changes that adopt
  existing configuration, cover stock files, repeat runs, and rejection of custom files before
  side effects. Keep validation that writes state inside the fixture.

## Documentation

- `README.md` gives the overview and configuration; `docs/restore.md` and `docs/maintenance.md` hold setup,
  restore order, commands, and recovery; `AGENTS.md` governs agent behavior. Avoid duplicating them.
  When a script's prerequisites or order change, update the restore order in `docs/restore.md`.
- Update affected documentation when behavior changes. Check paths, commands, links, anchors, and code fences.
  Label prepared-but-unverified behavior and keep temporary observations out of permanent rules.
