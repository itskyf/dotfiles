# Dotfiles

Source-controlled workstation setup with [mise](https://mise.jdx.dev/).

## Setup

Install mise and review any existing `~/.config/mise` and conflicting dotfiles before adopting. Ensure Git can access the dotfiles repository before adopting it (for a private repository, arrange initial authentication separately).

Install packages and deploy dotfiles first:

```shell
mise bootstrap --adopt itskyf/dotfiles --only packages,dotfiles --yes
```

### Secret Service

Configure a working Secret Service before authenticating with GitHub CLI, which otherwise may fall back to plaintext token storage.

- **Fedora Silverblue 45:** Use the existing oo7 daemon and desktop login/PAM unlock. No additional password setup is needed when the desktop keyring is already unlocked.
- **Fedora WSL 2:** Follow the one-time setup below.
- **APT-based distributions:** Use a Secret Service provider available for the distribution. The Debian [rust-oo7](https://tracker.debian.org/pkg/rust-oo7) source package supplies a Rust library, not the daemon; oo7-daemon is therefore installed only through DNF.

On Silverblue, oo7 should already be part of the base image. If it is missing, install it through the host's RPM-OSTree workflow and boot into the new deployment before proceeding.

#### Fedora WSL 2

Ensure systemd is PID 1 and the user D-Bus session works:

```shell
ps --pid 1 --format comm=
systemctl --version
busctl --user list
systemctl --user cat oo7-daemon.service
```

If necessary, enable systemd in `/etc/wsl.conf`:

```ini
[boot]
systemd=true
```

Run `wsl --shutdown` in Windows PowerShell and reopen Fedora. See [Microsoft's WSL systemd documentation](https://learn.microsoft.com/en-us/windows/wsl/systemd/).

The [oo7 daemon documentation](https://docs.rs/crate/oo7-daemon/latest) describes automatic keyring unlock using systemd encrypted credentials (systemd 258 or newer). Verify that the installed service imports `oo7.keyring-encryption-password`.

Run the following once in Bash as your normal Linux user, not with sudo. Enter a strong keyring password; if a keyring already exists, enter its current password. The guard prevents replacing an existing encrypted credential.

```bash
(
  set -o pipefail
  umask 077
  credential_dir="${XDG_CONFIG_HOME:-$HOME/.config}/credstore.encrypted"
  credential="$credential_dir/oo7.keyring-encryption-password"
  mkdir --parents "$credential_dir" || exit 1

  if ! test -e "$credential"; then
    systemd-ask-password --no-newline "oo7 keyring password:" |
      systemd-creds encrypt --user --name=oo7.keyring-encryption-password - "$credential" ||
      exit 1
  fi

  systemctl --user enable oo7-daemon.service &&
    systemctl --user restart oo7-daemon.service
)
```

Do not commit the encrypted credential or its password to the dotfiles repository. It is machine/user-specific. Do not bypass encryption with `--with-key=null` if credential creation fails. Automatic unlock does not protect against processes running as the same user.

Check the daemon and D-Bus name:

```shell
systemctl --user status oo7-daemon.service
busctl --user status org.freedesktop.secrets
```

For troubleshooting:

```shell
journalctl --user --unit oo7-daemon.service --boot --no-pager
```

### Authenticate and complete bootstrap

After Secret Service is available and unlocked, run:

```shell
mise bootstrap --only services --yes
MISE_EXEC_AUTO_INSTALL=false mise exec -- gh auth login --hostname github.com --git-protocol https
MISE_EXEC_AUTO_INSTALL=false mise exec -- gh auth status --hostname github.com
```

Verify that GitHub CLI reports `(keyring)`, not a token stored in a configuration file, before completing bootstrap:

```shell
mise bootstrap
```

On WSL, repeat the status check after `wsl --shutdown` and reopening Fedora to verify persistent storage and automatic unlock.

If migrating from an existing plaintext token, authenticate again and verify keyring storage. See [GitHub CLI authentication documentation](https://cli.github.com/manual/gh_auth_login).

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
