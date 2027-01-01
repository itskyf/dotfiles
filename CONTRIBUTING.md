# Contributing

This guide applies to every repository that links to it.
Each repository's own `CONTRIBUTING.md` adds only what is specific to it.
Update behavior, documentation and checks together.

## Design principles

- [Separation of concerns](https://learn.microsoft.com/en-us/dotnet/architecture/modern-web-apps-azure/architectural-principles#separation-of-concerns) — Separate components that need to vary independently, and make ownership explicit.
- [Single source of truth](https://docs.gitlab.com/development/documentation/styleguide/#documentation-is-the-single-source-of-truth-ssot) — Reuse the same declarations wherever a value is needed, including tests.
  When tools require separate declarations of a shared value, check that they agree.

## Engineering conventions

Use built-in features and documented defaults where they meet the project's requirements.
Add a wrapper only for project-specific behavior.
Extract a shared component only when existing uses need it, because [duplication is preferable to coupling to the wrong abstraction](https://learn.microsoft.com/en-us/dotnet/architecture/modern-web-apps-azure/architectural-principles#dont-repeat-yourself-dry).
Prefer clear code to comments, and use a short comment beside a non-obvious choice to [explain why it exists](https://google.github.io/eng-practices/review/reviewer/looking-for.html#comments).
For a workaround, describe or link to the conditions that trigger the problem and the checks for safe removal.

Rely on checks that tools and dependencies already perform.
Add checks for uncovered integration constraints or material failures that upstream would catch too late.

Keep reusable shell logic in files the shared checks can lint and format.
Invoke those scripts directly from configuration and documentation.
Use long options such as `--help` where supported and symbolic `chmod` modes such as `u=rwx,go=`.

## Documentation

### Where knowledge belongs

| Reader's question | Authoritative source |
| --- | --- |
| Where do I start? | Root README of the affected repository for navigation |
| What does a component provide and how do I use or verify it? | Closest README for its interface, prerequisites, procedures and expected outcomes |
| How do the parts interact? | Architecture overview for behavior, boundaries and risks |
| Why did we choose this design? | [Architecture decision record](#architecture-decisions) at the scope of the choice |
| What values, versions and constraints apply? | Code, configuration and lockfiles, with comments for constraints they cannot express |
| What do we verify? | Executable checks for repeatable assertions |
| What evidence supports this change? | [Change description](https://google.github.io/eng-practices/review/developer/cl-descriptions.html) with sources and limitations |
| What passed for a given revision? | [Review results](#review) for observed behavior and gaps |
| How do we work? | This guide and the guides a repository links for shared conventions, each repository's `CONTRIBUTING.md` for local rules, applicable `AGENTS.md` files for agent instructions and issues for follow-up work |

[Link to existing guidance](https://google.github.io/styleguide/docguide/best_practices.html#duplication-is-evil) and summarize only what readers need to understand the local context or act safely.
Use relative links within a repository and absolute GitHub links to `main` across repositories.
Use [arc42 building block views](https://docs.arc42.org/section-5/) when responsibilities and interfaces need explanation.
Distinguish intended behavior, implementation and observed results.

### Architecture decisions

Check existing records first and follow [arc42 decision guidance](https://docs.arc42.org/section-9/) for significant choices.
Assign the next permanent number in the decision directory and use the [`NNNN-short-name.md` convention](https://adr.github.io/madr/decisions/0005-use-dashes-in-filenames.html).
Start the title with the same number followed by a short noun phrase naming the architectural choice.
Base the rationale on requirements and documented behavior, and cite an experiment only as an observation with its setup and limits.
Include the conditions that would justify revisiting a decision.
When maintainers need the rationale to change code safely, cite `ADR <scope>/NNNN` in a comment.
Use the repository name and the path to the directory containing `docs/decisions/` as the scope, such as `ADR <repository>/<directory>/0001`.

Revise proposals in place and consolidate obsolete alternatives during design.
Acceptance records a design choice and does not certify the implementation.
Preserve a superseded decision and link its replacement when readers still need the history.

### Markdown and command examples

Write one sentence per Markdown source line without hard wrapping prose.
Link material claims, constraints and procedures to primary sources, using version-specific references where behavior varies by release.
Use Mermaid when it helps the reader grasp a boundary, dependency, or runtime path faster than prose.
Include an [accessible title and description](https://mermaid.js.org/intro/syntax-reference.html#accessibility) with `accTitle` and `accDescr`.

Write [copyable commands](https://developers.google.com/style/code-syntax) for readers who paste the entire Markdown block.
State the working directory, prerequisites, required variables and side effects first.
Keep prompt symbols, output and alternatives outside the block.
Chain steps with `&&` only when the next step is wrong or useless after a failure, and start a new block after any required choice, review or approval.

## Shared checks

Each repository's `hk.pkl` extends the [common checks](hk.pkl) with steps for its own tools.
From the repository root, run them with the tools from `mise.toml`.
Use `--staged` for staged changes or `--pr` for the current branch or PR, or pass specific files.

```shell
hk check --staged
```

Match tests to the risk.

## Review

- Record the tested revision, relevant versions, environment, procedure, results and gaps.
- Trace each change from its authoritative source to callers, examples and checks.
  Remove stale guidance and reassess workarounds when dependencies or requirements change.
- Weigh independent evidence and counterexamples against the project's versions and requirements.
  Distinguish documented capabilities from explicit requirements and recommendations.
  Distinguish reported outcomes from what you verified directly.
  Verify how the selected mechanisms work together.
- Compare viable options, including keeping the current design, on correctness, cost, ownership and growth.
  State the assumptions and limits of the chosen approach.
  Assess migration separately from the preferred target.
- Automate conventions that tools can enforce reliably.
  [Review changed lines](https://google.github.io/eng-practices/review/reviewer/looking-for.html#style) for the remaining conventions.
- Exclude disposable artifacts and credentials from source reviews.
