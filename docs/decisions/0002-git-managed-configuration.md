# 0002. Git-managed configuration

Status: Accepted

## Context

This repository holds the mise global configuration and dotfiles for every workstation.
Git must remain the source of truth, so that changes can be reviewed before other machines apply them.

Some applications write machine-specific state, such as trusted project paths, to the same files as their settings.

## Decision

[`mise bootstrap --adopt`](https://mise.jdx.dev/bootstrap/from-repository.html#global-mise-configuration) makes a Git checkout of this repository the active global configuration.

`home/` mirrors `~/` through a symlink for each file, so edits appear in Git and new files need no configuration entry.
[`config.toml`](../../config.toml) declares the exceptions.
When an application also writes to a file, [merge](https://mise.jdx.dev/dotfiles/edits.html#merge) only the keys this repository owns and leave the rest to the application.

## Alternatives and consequences

- **[Bootstrap project](https://mise.jdx.dev/bootstrap/from-repository.html#a-bootstrap-project) (`--from`).**
  It keeps the checkout apart from the global configuration unless `--from-dir` and `--config-dir` link them.
- **[Setup repository](https://mise.jdx.dev/bootstrap/from-repository.html#shared-dotfile-history) (`--adopt`).**
  It syncs tracked files through history that mise manages instead of reviewed commits.
- **Symlinks for files that applications write.**
  Machine-specific state would appear as changes in Git.
- **Copies for files that applications write.**
  Each apply would overwrite the application's state.

Merged files need `mise dot apply` after each source edit, which also resets owned keys that the application changed.
Reconsider setup repositories if they can sync from reviewed commits.
