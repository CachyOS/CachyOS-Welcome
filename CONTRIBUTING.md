# Contributing to CachyOS Welcome

## Reporting a problem

Search open and closed issues and PRs first. Include the Welcome version
or commit, whether this happened on a live ISO or an installed system,
the exact steps, what you expected and what you saw.

If a small reproducer is possible, include it in the issue or PR. Paste
the command and input, attach a minimal config, give precise UI steps or
link the exact test. Try the example as shared. Remove unrelated setup,
credentials and personal details. If another attempt risks data loss or
network access, give the original evidence and explain the limitation.

A rare failure in a supported workflow is worth reporting. For a niche
setup, show the impact and confirm maintainer interest before writing a
fix. Skip purely hypothetical issues and respect previous decisions.
For features, explain the task, workaround and one verifiable outcome.
Discuss broad changes and new dependencies before implementing them.

## Building and checking

On CachyOS, install the build dependencies and use rustup to provide
nightly Rust with Clippy and rustfmt.

```sh
sudo pacman -S --needed base-devel meson git lld llvm clang pciutils gtk3
rustup toolchain install nightly --profile minimal --component rustfmt --component clippy
./scripts/check
```

CI runs the same script. It configures Meson in `build/check`, builds
with Cargo, runs the test suite, checks all targets with Clippy and
verifies formatting. For local GTK testing, run the checked binary
`./target/debug/cachyos-hello`. Use an isolated session or VM for changes
that affect the real system.

## Sending a patch

- Start from `develop`. Keep commits small, buildable and focused on one
  change. Follow the local history, for example
  `window: match locale page directories exactly`.
- Share behavior between the GTK and CLI paths. Reuse typed actions and
  existing helpers. Keep blocking operations off the GTK thread.
- Use the Fluent catalogs in `i18n/` for UI text. Preserve variables and
  markup. Keep translation-only changes in the affected locale.
- For a fix, repeat the same example on the base and the patch. Cover a
  nearby unaffected case and add a regression test when practical.
  Include screenshots for visible changes. Check the actual outcome of
  a tweak, including what happens if a command fails or is cancelled.
- Every contributing agent must pass `./scripts/check` and all relevant
  additional tests before handoff. Repeat the checks on the final diff
  with the same flags as CI. If a required check fails or cannot run, stay
  in draft and explain the blocker.

Read the full diff and verify every hunk, including AI-assisted changes.
Explain the problem, the code you reused and the results you observed.
Report test counts and distinguish automated checks from a live desktop
or service test.
