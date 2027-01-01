# 0001. Release-based sharing of tool versions

Status: Accepted

## Context

Other repositories [`include`](https://mise.jdx.dev/configuration.html#include) `.mise/config.toml` to share its tools.
Each tool update should reach them as a Renovate PR, so their checks run before they adopt it.

- mise locks included tools in the including repository's lockfile, so `.mise/mise.lock` applies only here.
- Renovate [updates the reference in `include` but does not read the included file](https://docs.renovatebot.com/modules/manager/mise/#remote-include-support).
  It cannot lock the included tools either, because it runs mise in [safe mode](https://docs.renovatebot.com/modules/manager/mise/#trust-model-for-lock-file-updates) by default.
- The [global configuration](../../config.toml) enables paranoid mode, which [requires a commit SHA](https://mise.jdx.dev/paranoid.html#remote-includes) for Git includes.

## Decision

This repository pins exact versions, commits its lockfile and publishes a release when the shared tools change.
Including repositories reference the release commit, pin their own tools and omit `mise.lock`.

## Alternatives and consequences

- **Commits from `main`.**
  Renovate can [follow a branch](https://docs.renovatebot.com/modules/manager/mise/#pinning-to-a-commit-sha) without releases, but changes to personal configuration would also open PRs in every including repository.
- **`latest` with a lockfile in each repository.**
  Versions would stay reproducible, but no PR would report outdated shared tools.
- **Exact versions with a lockfile in each repository.**
  Recorded checksums would reveal a replaced download even when the publisher's checksum changed with it.
  Someone would have to run `mise lock` in each repository after every release.
- **[`mise upgrade --pr`](https://mise.jdx.dev/dev-tools/upgrade-prs.html) instead of Renovate.**
  It covers included tools but is experimental.

Without a lockfile, protection depends on the [checksums, signatures or attestations](https://mise.jdx.dev/security.html#download-verification) each publisher provides.
Reconsider lockfiles when a repository needs stronger protection or Renovate can lock included tools.
