#!/usr/bin/env bash

# Prevent accidental disclosure of secrets.
set +o xtrace
set +o allexport
set -o errexit
set -o nounset
set -o pipefail

readonly program_name="${0##*/}"

# One line per event: <RFC 3339 UTC time> <LEVEL> [<script>] <message> [key=value ...]
# Logs go to stderr so stdout stays reserved for command output.
log() {
	local level="$1"
	shift
	printf '%s %-5s [%s] %s\n' \
		"$(date --utc '+%Y-%m-%dT%H:%M:%SZ')" \
		"$level" "$program_name" "$*" >&2
}

info() {
	log INFO "$@"
}

die() {
	log ERROR "$@"
	exit 1
}

cleanup() {
	local status=$?

	unset BW_SESSION ssh_key

	if ! bw lock >/dev/null; then
		log ERROR 'Failed to lock Bitwarden vault.'
		status=1
	fi

	exit "$status"
}

if [[ $# -eq 1 && $1 == --help ]]; then
	printf 'Usage: %s ITEM_ID\n' "$program_name"
	exit 0
fi

[[ $# -eq 1 && -n "$1" && $1 != -* ]] ||
	die "Usage: $program_name ITEM_ID"

unset BW_SESSION ssh_key

vault_status=$(
	bw status |
		jq --exit-status --raw-output '.status'
) || die 'Failed to determine Bitwarden status.'

trap cleanup EXIT
trap 'exit 129' HUP
trap 'exit 130' INT
trap 'exit 143' TERM

case "$vault_status" in
unauthenticated)
	info 'Logging in to Bitwarden.'
	BW_SESSION=$(bw login --raw) ||
		die 'Bitwarden login failed.'
	;;
locked | unlocked)
	info 'Unlocking Bitwarden vault.'
	BW_SESSION=$(bw unlock --raw) ||
		die 'Bitwarden unlock failed.'
	;;
*)
	die 'Unexpected Bitwarden vault status.'
	;;
esac

[[ -n "$BW_SESSION" ]] ||
	die 'Bitwarden returned an empty session key.'

ssh_key=$(
	BW_SESSION="$BW_SESSION" bw get item "$1" |
		jq --exit-status --compact-output '.sshKey | objects'
) || die 'Failed to retrieve SSH key from Bitwarden.'

unset BW_SESSION

bw lock >/dev/null || die 'Failed to lock Bitwarden vault.'
trap - EXIT

info 'Bitwarden vault locked.'

fingerprint=$(
	printf '%s\n' "$ssh_key" |
		jq --exit-status --raw-output \
			'.keyFingerprint | strings | select(length > 0)'
) || die 'Missing SSH key fingerprint.'

# Exit status 1 also occurs when the agent has no identities.
identities=$(ssh-add -l) ||
	[[ $? -eq 1 ]] ||
	die 'Failed to query SSH agent.'

if printf '%s\n' "$identities" |
	cut --delimiter=' ' --fields=2 |
	grep --fixed-strings --line-regexp -- "$fingerprint" >/dev/null; then
	info 'SSH key already loaded.'
	exit 0
fi

printf '%s\n' "$ssh_key" |
	jq --exit-status --raw-output \
		'.privateKey | strings | select(length > 0)' |
	ssh-add - ||
	die 'Failed to import SSH key.'

unset ssh_key

info 'SSH key imported successfully.'
