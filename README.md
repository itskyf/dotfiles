# Dotfiles

Source-controlled workstation setup with [mise](https://mise.jdx.dev/) and shared tooling for other repositories.
The [decision records](docs/decisions/) explain the design.
The [contribution guide](CONTRIBUTING.md) holds the conventions that other repositories share.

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

Put the age key for fnox in `~/.config/fnox/age.txt`.

On Fedora WSL, [set a keyring password](https://docs.rs/crate/oo7-daemon/latest) once as your user (systemd 258+).
Use the existing keyring password if you have one.
Skip this on Silverblue or if the credential already exists.

```shell
mkdir --parents ~/.config/credstore.encrypted
systemd-ask-password -n | systemd-creds encrypt --user --name=oo7.keyring-encryption-password - ~/.config/credstore.encrypted/oo7.keyring-encryption-password
```

Start services and sign in to GitHub:

```shell
mise bootstrap --only services --yes
mise exec github-cli@latest -- gh auth login --hostname github.com --git-protocol https
mise exec github-cli@latest -- gh auth status --hostname github.com
```

Once `gh auth status` reports `(keyring)`, run `mise bootstrap` to finish.

## Manage dotfiles

See the mise [dotfiles documentation](https://mise.jdx.dev/dotfiles.html) for adding, editing, and applying dotfiles.
Commit changes in `~/.config/mise`.

To remove a dotfile that a dotfile group deploys, delete its source from `home/` and any entry for it in [`config.toml`](config.toml), then run `mise dot apply --prune`.

Pruning does not cover entries in `[dotfiles]`.
For one of those, run `mise dot unapply <path>` before removing its source and entry.
`unapply` leaves merged keys in place, so remove those by hand.

## Update

```shell
mise bootstrap --update --prune-dotfiles
```
