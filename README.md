# Dotfiles

Source-controlled workstation setup with [mise](https://mise.jdx.dev/).

## Setup

Install mise and review any existing `~/.config/mise` and conflicting dotfiles before adopting.

### WSL 2

Set the following in `/etc/wsl.conf` to enable systemd and [avoid Podman's shared mount warning](https://github.com/microsoft/WSL/issues/7477#issuecomment-1031102105):

```ini
[boot]
systemd=true
command="mount --make-rshared /"
```

Run `wsl --shutdown` in Windows PowerShell and reopen the distribution.

### Bootstrap

```shell
mise bootstrap --adopt itskyf/dotfiles --only packages,dotfiles --yes
```

On Fedora WSL, configure [oo7 automatic unlock](https://docs.rs/crate/oo7-daemon/latest) once as your normal user (systemd 258 or newer). Use the existing keyring password if applicable, and skip credential creation if it already exists.

```bash
mkdir --parents "${XDG_CONFIG_HOME:-$HOME/.config}/credstore.encrypted"
systemd-ask-password --no-newline | systemd-creds encrypt --user --name=oo7.keyring-encryption-password - "${XDG_CONFIG_HOME:-$HOME/.config}/credstore.encrypted/oo7.keyring-encryption-password"
systemctl --user enable oo7-daemon.service
systemctl --user restart oo7-daemon.service
```

Skip this step on Silverblue when the keyring is unlocked by desktop login. On APT-based distributions, use an available Secret Service provider instead. Keep credentials out of Git.

Authenticate GitHub before completing bootstrap:

```shell
MISE_EXEC_AUTO_INSTALL=false mise exec -- gh auth login --hostname github.com --git-protocol https
MISE_EXEC_AUTO_INSTALL=false mise exec -- gh auth status --hostname github.com
```

Confirm that the token is stored in `(keyring)`, then finish:

```shell
mise bootstrap
```

## Manage dotfiles

```shell
mise dot add ~/.config/example/config
mise dot edit ~/.config/example/config
mise dot edit --apply ~/.config/starship.toml
mise dot status
mise dot apply
```

To stop deploying a group-managed file, delete its source and prune its symlink:

```shell
cd ~/.config/mise
git rm home/.config/example/config
mise dot apply --prune
```

For whole-directory links such as `~/.config/fish` and `~/.config/nvim`, run `mise dot unapply <directory>` before removing the corresponding group entry and source.

Review changes before committing:

```shell
cd ~/.config/mise
git status --short
git diff
git add --all
git diff --cached
git commit --message "chore: update dotfiles"
```

## Update

```shell
mise bootstrap --adopt itskyf/dotfiles --update --prune-dotfiles
```

## Why this design?

- **`--adopt` over `--from`:** The Git checkout becomes the global mise configuration instead of remaining a separate bootstrap project.
- **Source-controlled over history-based:** Git commits and PRs remain the source of truth rather than `mise dot track`.
- **One group over per-file mappings:** New sources in `home/` deploy automatically with `symlink-each`; exceptions use explicit entries.
- **No Git manifest:** `mise dot add` can capture new group files and `mise dot apply --prune` removes orphaned links; `.gitignore` controls Git tracking, not deployment.
- **Isolated development tools:** `.mise/config.toml` and `.mise/mise.lock` are scoped to the repository rather than global tools.
