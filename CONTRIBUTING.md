# Contributing to CachyOS Welcome

## Reporting a problem

Search open and closed issues and PRs first. Give the version or commit
and whether Welcome ran on a live ISO or an installed system. Redact
credentials and personal details.

Include the smallest tested reproducer in the issue or PR when safe.
Give exact steps, attach minimal input or link a regression test. State
expected and actual results. If repeating it risks data loss or
network access, share the original evidence and explain the limitation.

Skip speculative or declined fixes. Show a real failure or broken contract.
For features, give the task, workaround and a verifiable outcome.
For niche setups, show the impact and confirm maintainer interest first.
Discuss broad changes and new dependencies before implementation.

## Building and checking

On CachyOS, install the build dependencies and use rustup to provide
nightly Rust with Clippy and rustfmt.

```sh
sudo pacman -S --needed base-devel meson git lld llvm clang pciutils gtk3
rustup toolchain install nightly --profile minimal --component rustfmt --component clippy
./scripts/check
```

CI runs the same Meson setup in `build/check`, Cargo build and tests,
`cargo clippy` on all targets and rustfmt. For GTK checks run
`./target/debug/cachyos-hello`. Isolate package, service and network changes
in a disposable session or VM. Report live GTK and D-Bus tests separately.

## Sending a patch

- Start from `develop`. Keep commits small, focused and buildable, e.g.
  `window: match locale page directories exactly`.
- Follow the [Rust](AGENTS.md#rust-and-system-state) and
  [GTK rules](AGENTS.md#gtk-and-fluent). Preserve Fluent variables and markup
  in `i18n/`. Keep translation-only changes in the affected locale.
- For fixes, repeat the same example on the base and patch, test a nearby
  unaffected case and add a regression test when practical. Include
  screenshots for visible changes.
- Review every hunk, including AI-assisted changes. Explain the problem and
  what you reused or removed.

For performance changes, follow the
[benchmark rules](ai/skills/code-review/SKILL.md#performance-changes).

Report commands, test counts, results and gaps. Keep the patch in draft
if any required check fails, is skipped or cannot run.
