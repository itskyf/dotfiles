# Dotfiles

Source-controlled workstation setup with mise and shared tooling for other repositories.
The [decision records](docs/decisions/) explain the design.
The [contribution guide](CONTRIBUTING.md) holds the conventions that other repositories share.

## Setup

### Prerequisites

- On WSL 2, edit `/etc/wsl.conf` to enable systemd and [fix Podman's mount warning](https://github.com/microsoft/WSL/issues/7477#issuecomment-1031102105), then run `wsl --shutdown` from Windows and reopen WSL:

  ```ini
  [boot]
  systemd=true
  command="mount --make-rshared /"
  ```

- Install [mise](https://mise.jdx.dev/installing-mise.html) and check existing dotfiles before adopting.

- On Fedora, upgrade system packages:

  ```shell
  sudo dnf upgrade --assumeyes --refresh
  ```

- On Fedora WSL (systemd 258+), [set a keyring password](https://docs.rs/crate/oo7-daemon/latest) unless the credential already exists.
  Use the existing keyring password if you have one:

  ```shell
  mkdir --parents ~/.config/credstore.encrypted &&
  	systemd-ask-password -n | systemd-creds encrypt --name=oo7.keyring-encryption-password --user - ~/.config/credstore.encrypted/oo7.keyring-encryption-password
  ```

- Put the age key for fnox in `~/.config/fnox/age.txt` and run `chmod u=r,go= ~/.config/fnox/age.txt`.

### Install

Install packages and deploy dotfiles:

```shell
mise bootstrap --adopt itskyf/dotfiles --only dotfiles,packages,plugins --yes
```

mise skips the `gh:` packages until `gh` is installed.
**On Silverblue, reboot before continuing.**

Start services and sign in to GitHub:

```shell
mise bootstrap --only services --yes &&
	mise exec github-cli@latest -- gh auth login --git-protocol https --hostname github.com
```

If `gh` reports `saved in plain text`, fix the keyring and sign in again.

Install the remaining tools:

```shell
mise bootstrap --yes
```

## Manage dotfiles

See the mise [dotfiles documentation](https://mise.jdx.dev/dotfiles.html) for adding, editing, and applying dotfiles.
Commit changes in `~/.config/mise`.

To remove a dotfile that a dotfile group deploys, delete its source from `home/` and any entry for it in [`config.toml`](config.toml), then run `mise dot apply --prune`.

Pruning does not cover entries in `[dotfiles]`.
For one of those, run `mise dot unapply <path>` before removing its source and entry.
`unapply` leaves merged keys in place, so remove those by hand.

## Update

```shell
mise bootstrap --prune-dotfiles --update
```
