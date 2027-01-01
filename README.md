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
MISE_EXEC_AUTO_INSTALL=false mise exec -- gh auth login --hostname github.com --git-protocol https
MISE_EXEC_AUTO_INSTALL=false mise exec -- gh auth status --hostname github.com
```

Put the age key for fnox in `~/.config/fnox/age.txt`.

Once `gh auth status` reports `(keyring)`, run `mise bootstrap` to finish.

## Manage dotfiles

See the mise [dotfiles documentation](https://mise.jdx.dev/dotfiles.html) for adding, editing, and applying dotfiles.
Commit changes in `~/.config/mise`.

To remove a dotfile, delete its source from `home/` and run `mise dot apply --prune`.
If it has an entry in [`config.toml`](config.toml), remove that entry too.
If that entry uses `mode = "symlink"`, run `mise dot unapply <path>` before removing either.

## Update

```shell
mise bootstrap --update --prune-dotfiles
```
