# Dotfiles

Source-controlled workstation setup with [mise](https://mise.jdx.dev/).

## Setup

Install mise and check existing dotfiles before adopting.

On WSL 2, edit `/etc/wsl.conf` to enable systemd and [fix Podman's mount warning](https://github.com/microsoft/WSL/issues/7477#issuecomment-1031102105):

```ini
[boot]
systemd=true
command="mount --make-rshared /"
```

Run `wsl --shutdown` from Windows and reopen WSL.

Install packages and deploy dotfiles:

```shell
mise bootstrap --adopt itskyf/dotfiles --only packages,dotfiles --yes
```

On Fedora WSL, [set a keyring password](https://docs.rs/crate/oo7-daemon/latest) once as your user (systemd 258+). Use the existing keyring password if you have one. Skip this on Silverblue or if the credential already exists.

```shell
mkdir --parents ~/.config/credstore.encrypted
systemd-ask-password --no-newline | systemd-creds encrypt --user --name=oo7.keyring-encryption-password - ~/.config/credstore.encrypted/oo7.keyring-encryption-password
```

Start services and sign in to GitHub:

```shell
mise bootstrap --only services --yes
MISE_EXEC_AUTO_INSTALL=false mise exec -- gh auth login --hostname github.com --git-protocol https
MISE_EXEC_AUTO_INSTALL=false mise exec -- gh auth status --hostname github.com
```

Once `gh auth status` reports `(keyring)`, run `mise bootstrap` to finish.

## Manage dotfiles

See the mise [dotfiles documentation](https://mise.jdx.dev/dotfiles.html) for adding, editing, and applying dotfiles. Commit changes in `~/.config/mise`.

To remove a dotfile, delete its source from `home/` and run `mise dot apply --prune`. For whole-directory symlinks (Fish and Neovim), run `mise dot unapply <path>` before removing the source and its config entry.

## Update

```shell
mise bootstrap --adopt itskyf/dotfiles --update --prune-dotfiles
```

## Why this design?

Mise supports three [repository workflows](https://mise.jdx.dev/bootstrap/from-repository.html):

- Bootstrap project (`--from`): applies a standalone setup without adopting its configuration.
- Global config (`--adopt`): uses a Git checkout as the active global configuration.
- Setup repository (`--adopt`): restores and syncs tracked dotfiles through mise-managed history.

This repository uses the global config workflow so that Git remains the source of truth for configuration, changes, and reviews.

- **Directory-based dotfiles:** `home/` mirrors `~/` using `symlink-each`, with overrides for directory symlinks and templates. New files require neither individual mappings nor Git staging.
- **Repository tooling:** `.mise/config.toml` and `.mise/mise.lock` keep linting tools reproducible across local development and CI, while global tools remain rolling.
