# 0003. Shared contribution guide

Status: Accepted

## Context

Other repositories share contribution rules.
A guide kept in one of them makes it describe the others, and copies of a guide drift.

## Decision

This repository owns the [shared contribution guide](../../CONTRIBUTING.md), which holds only rules that apply to any repository.
Rules for one kind of project stay with the repositories of that kind.
Links follow `main`, so a guide change applies without a release.

## Alternatives and consequences

- **Keep the guide in one of those repositories.**
  Nothing moves, but that repository has to know about the others.
- **Add project-specific rules here.**
  Linking would take one file, but this repository would have to know what its consumers build.
- **Pin guide links to a release.**
  Each repository would review guide changes, but every change would need a release and an update in each repository.

Readers and agents need access to this repository to read the guide.
Reconsider pinned links when a guide change breaks a repository's checks or procedures.
