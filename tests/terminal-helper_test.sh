#!/usr/bin/env bash

set -euo pipefail

repo_dir="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)"
helper="${HELPER:-$repo_dir/src/scripts/terminal-helper}"
test_dir="$(mktemp -d)"
work="$test_dir/tmp"
notify_log="$test_dir/notify.log"
terminal_log="$test_dir/terminal.log"
launcher_log="$test_dir/launcher.log"

cleanup() {
    rm -rf -- "$test_dir"
}
trap cleanup EXIT

mkdir -p "$work"
: >"$notify_log"
: >"$terminal_log"
: >"$launcher_log"

BASH_BIN="$(type -P bash)"
MKDIR_BIN="$(type -P mkdir)"
MKTEMP_BIN="$(type -P mktemp)"
RM_BIN="$(type -P rm)"
SLEEP_BIN="$(type -P sleep)"

new_bin() {
    local bin="$1"
    rm -rf -- "$bin"
    mkdir -p "$bin"
    ln -s "$BASH_BIN" "$bin/bash"
    ln -s "$MKDIR_BIN" "$bin/mkdir"
    ln -s "$MKTEMP_BIN" "$bin/mktemp"
    ln -s "$RM_BIN" "$bin/rm"
    ln -s "$SLEEP_BIN" "$bin/sleep"
    cat >"$bin/notify-send" <<'EOF'
#!/usr/bin/bash
printf '%s\n' "$*" >>"$NOTIFY_LOG"
EOF
    chmod 755 "$bin/notify-send"
}

write_marker_cmd() {
    printf 'printf "%%s" %q > %q' "$2" "$1"
}

reset_test_state() {
    rm -rf -- "$work"
    mkdir -p "$work"
    : >"$notify_log"
    : >"$terminal_log"
    : >"$launcher_log"
    TEST_TERMINAL=""
}

run_helper() {
    local bin="$1"
    shift
    local rc=0
    PATH="$bin" TMPDIR="$work" NOTIFY_LOG="$notify_log" TERMINAL_LOG="$terminal_log" \
        LAUNCHER_LOG="$launcher_log" TERMINAL="${TEST_TERMINAL-}" \
        "$helper" "$@" >"$test_dir/stdout" 2>"$test_dir/stderr" || rc=$?
    return "$rc"
}

assert_clean_work() {
    local leftover
    leftover="$(find "$work" -mindepth 1 -print -quit)"
    if [[ -n "$leftover" ]]; then
        echo "leftover temporary file: $leftover" >&2
        exit 1
    fi
}

assert_notified() {
    grep -Fq -- "$1" "$notify_log" || {
        echo "missing notification: $1" >&2
        cat "$notify_log" >&2
        exit 1
    }
}

assert_file_contains() {
    [[ -f "$1" ]] || {
        echo "missing file: $1" >&2
        exit 1
    }
    [[ "$(<"$1")" == "$2" ]] || {
        echo "unexpected content in $1: $(<"$1")" >&2
        exit 1
    }
}

# A non-blocking launcher returns before the terminal reads the generated
# script. The helper must not delete the script until the command has run.
bin="$test_dir/bin-handoff"
new_bin "$bin"
cat >"$bin/alacritty" <<'EOF'
#!/usr/bin/bash
( sleep 0.2; exec "${@:2}" ) &
exit 0
EOF
chmod 755 "$bin/alacritty"
reset_test_state
marker="$test_dir/marker-handoff"
run_helper "$bin" "$(write_marker_cmd "$marker" handoff-ok)" || {
    echo "non-blocking terminal test failed" >&2
    cat "$test_dir/stderr" >&2
    exit 1
}
assert_file_contains "$marker" handoff-ok
assert_clean_work

# $TERMINAL is documented as the first choice, even when another known
# terminal is installed and comes earlier in the built-in order.
bin="$test_dir/bin-terminal"
new_bin "$bin"
cat >"$bin/alacritty" <<'EOF'
#!/usr/bin/bash
printf '%s\n' alacritty >>"$TERMINAL_LOG"
exit 0
EOF
cat >"$bin/st" <<'EOF'
#!/usr/bin/bash
printf '%s\n' st >>"$TERMINAL_LOG"
exec "$@"
EOF
chmod 755 "$bin/alacritty" "$bin/st"
reset_test_state
TEST_TERMINAL=st
marker="$test_dir/marker-terminal"
run_helper "$bin" "$(write_marker_cmd "$marker" terminal-ok)" || {
    echo "\$TERMINAL test failed" >&2
    cat "$test_dir/stderr" >&2
    exit 1
}
assert_file_contains "$marker" terminal-ok
assert_file_contains "$terminal_log" st
assert_clean_work

# A terminal that fails to start is skipped in favour of the next candidate.
bin="$test_dir/bin-fallback"
new_bin "$bin"
rm -f "$bin/sleep"
cat >"$bin/sleep" <<'EOF'
#!/usr/bin/bash
exit 0
EOF
cat >"$bin/rio" <<'EOF'
#!/usr/bin/bash
printf '%s\n' rio >>"$TERMINAL_LOG"
exit 1
EOF
cat >"$bin/st" <<'EOF'
#!/usr/bin/bash
printf '%s\n' st >>"$TERMINAL_LOG"
exec "$@"
EOF
chmod 755 "$bin/sleep" "$bin/rio" "$bin/st"
reset_test_state
marker="$test_dir/marker-fallback"
run_helper "$bin" "$(write_marker_cmd "$marker" fallback-ok)" || {
    echo "fallback test failed" >&2
    cat "$test_dir/stderr" >&2
    exit 1
}
assert_file_contains "$marker" fallback-ok
assert_file_contains "$terminal_log" $'rio\nst'
assert_clean_work

# Alacritty must not retry itself through the software-rendering fallback when
# the command actually ran and the launcher then returned non-zero.
bin="$test_dir/bin-alacritty-once"
new_bin "$bin"
cat >"$bin/alacritty" <<'EOF'
#!/usr/bin/bash
printf '%s\n' alacritty >>"$TERMINAL_LOG"
"${@:2}"
exit 1
EOF
chmod 755 "$bin/alacritty"
reset_test_state
run_log="$test_dir/run-alacritty-once"
rm -f "$run_log"
run_helper "$bin" "echo run >> $(printf '%q' "$run_log")" || {
    echo "alacritty single-execution test failed" >&2
    cat "$test_dir/stderr" >&2
    exit 1
}
assert_file_contains "$terminal_log" alacritty
assert_file_contains "$run_log" run
assert_clean_work

# The software-rendering fallback is a separate attempt after the first
# Alacritty launch fails without starting the command.
bin="$test_dir/bin-alacritty-software"
new_bin "$bin"
rm -f "$bin/sleep"
cat >"$bin/sleep" <<'EOF'
#!/usr/bin/bash
exit 0
EOF
cat >"$bin/alacritty" <<'EOF'
#!/usr/bin/bash
if [[ "${LIBGL_ALWAYS_SOFTWARE:-}" == "1" ]]; then
    printf '%s\n' alacritty-software >>"$TERMINAL_LOG"
    exec "${@:2}"
fi
printf '%s\n' alacritty-normal >>"$TERMINAL_LOG"
exit 1
EOF
chmod 755 "$bin/sleep" "$bin/alacritty"
reset_test_state
marker="$test_dir/marker-alacritty-software"
run_helper "$bin" "$(write_marker_cmd "$marker" software-ok)" || {
    echo "alacritty software fallback test failed" >&2
    cat "$test_dir/stderr" >&2
    exit 1
}
assert_file_contains "$marker" software-ok
assert_file_contains "$terminal_log" $'alacritty-normal\nalacritty-software'
assert_clean_work

# A launcher can return non-zero and still hand the command off later. Waiting
# the full startup window prevents a fallback terminal from running it twice.
bin="$test_dir/bin-delayed-handoff"
new_bin "$bin"
cat >"$bin/rio" <<'EOF'
#!/usr/bin/bash
printf '%s\n' rio >>"$TERMINAL_LOG"
( sleep 2.4; exec "${@:2}" ) &
exit 1
EOF
cat >"$bin/st" <<'EOF'
#!/usr/bin/bash
printf '%s\n' st >>"$TERMINAL_LOG"
exec "$@"
EOF
chmod 755 "$bin/rio" "$bin/st"
reset_test_state
marker="$test_dir/marker-delayed-handoff"
run_helper "$bin" "$(write_marker_cmd "$marker" delayed-ok)" || {
    echo "delayed handoff test failed" >&2
    cat "$test_dir/stderr" >&2
    exit 1
}
assert_file_contains "$marker" delayed-ok
assert_file_contains "$terminal_log" rio
assert_clean_work

# If a delayed handoff starts only after the timeout let the helper fall back,
# the outer wrapper claims execution before running the launcher. Only one
# terminal runs the command and only one invokes pkexec.
bin="$test_dir/bin-claim-guard"
new_bin "$bin"
rm -f "$bin/sleep"
cat >"$bin/sleep" <<'EOF'
#!/usr/bin/bash
exit 0
EOF
fallback_marker="$test_dir/guard-fallback-started"
rio_attempt_marker="$test_dir/guard-rio-attempt"
rio_done_marker="$test_dir/guard-rio-done"
cat >"$bin/pkexec" <<EOF
#!/usr/bin/bash
printf '%s\n' pkexec >>"\$LAUNCHER_LOG"
dir="\${2%/*}"
[[ -s "\$dir/started" ]] || exit 99
exec "\$@"
EOF
cat >"$bin/rio" <<EOF
#!/usr/bin/bash
printf '%s\n' rio >>"\$TERMINAL_LOG"
(
    for _ in {1..1000}; do
        [[ -e $(printf '%q' "$fallback_marker") ]] && break
        $SLEEP_BIN 0.01
    done
    : > $(printf '%q' "$rio_attempt_marker")
    "\${@:2}"
    rc=\$?
    printf '%s\n' "\$rc" > $(printf '%q' "$rio_done_marker")
) &
exit 1
EOF
cat >"$bin/st" <<EOF
#!/usr/bin/bash
printf '%s\n' st >>"\$TERMINAL_LOG"
: > $(printf '%q' "$fallback_marker")
for _ in {1..1000}; do
    [[ -e $(printf '%q' "$rio_attempt_marker") ]] && break
    $SLEEP_BIN 0.01
done
exec "\$@"
EOF
chmod 755 "$bin/sleep" "$bin/pkexec" "$bin/rio" "$bin/st"
reset_test_state
run_log="$test_dir/run-claim-guard"
rm -f "$run_log" "$rio_attempt_marker" "$rio_done_marker"
guard_cmd="$(printf 'echo run >> %q; %q 0.4' "$run_log" "$SLEEP_BIN")"
run_helper "$bin" -s "pkexec bash" "$guard_cmd" || {
    echo "claim guard test failed" >&2
    cat "$test_dir/stderr" >&2
    exit 1
}
for _ in {1..1000}; do
    [[ -e "$rio_done_marker" ]] && break
    "$SLEEP_BIN" 0.01
done
[[ -e "$rio_attempt_marker" ]] || {
    echo "delayed rio handoff never attempted to run the wrapper" >&2
    exit 1
}
assert_file_contains "$rio_done_marker" 0
assert_file_contains "$run_log" run
assert_file_contains "$launcher_log" pkexec
assert_clean_work

# A failing command still finishes the script normally; the shell status must
# not be mistaken for a terminal launch failure.
bin="$test_dir/bin-failing-command"
new_bin "$bin"
cat >"$bin/alacritty" <<'EOF'
#!/usr/bin/bash
exec "${@:2}"
EOF
chmod 755 "$bin/alacritty"
reset_test_state
marker="$test_dir/marker-failing-command"
run_helper "$bin" "false; $(write_marker_cmd "$marker" continued)" || {
    echo "failing command should not fail the helper" >&2
    cat "$test_dir/stderr" >&2
    exit 1
}
assert_file_contains "$marker" continued
assert_clean_work

# 126/127 can mean cancellation or a failure to execute. Do not retry (or try
# the Alacritty fallback), and do not claim the user canceled it.
bin="$test_dir/bin-canceled"
new_bin "$bin"
cat >"$bin/alacritty" <<'EOF'
#!/usr/bin/bash
printf '%s\n' alacritty >>"$TERMINAL_LOG"
exit 126
EOF
chmod 755 "$bin/alacritty"
reset_test_state
marker="$test_dir/marker-canceled"
rc=0
run_helper "$bin" "$(write_marker_cmd "$marker" canceled)" || rc=$?
[[ "$rc" -eq 3 ]] || {
    echo "expected exit 3 for 126 failure, got $rc" >&2
    exit 1
}
[[ ! -e "$marker" ]]
assert_file_contains "$terminal_log" alacritty
assert_notified "Command not started"
assert_notified "(exit 126)"
assert_clean_work

# A non-blocking terminal that returns 0 must still report a canceled pkexec
# authentication from the wrapper's status file, not as an unfinished command.
bin="$test_dir/bin-async-pkexec-cancel"
new_bin "$bin"
cat >"$bin/pkexec" <<EOF
#!/usr/bin/bash
printf '%s\n' pkexec >>"\$LAUNCHER_LOG"
$SLEEP_BIN 0.3
exit 126
EOF
cat >"$bin/alacritty" <<'EOF'
#!/usr/bin/bash
( exec "${@:2}" ) &
exit 0
EOF
chmod 755 "$bin/pkexec" "$bin/alacritty"
reset_test_state
marker="$test_dir/marker-async-cancel"
rc=0
run_helper "$bin" -s "pkexec bash" "$(write_marker_cmd "$marker" canceled)" || rc=$?
[[ "$rc" -eq 3 ]] || {
    echo "expected exit 3 for async 126 failure, got $rc" >&2
    exit 1
}
[[ ! -e "$marker" ]]
assert_file_contains "$launcher_log" pkexec
assert_notified "Command not started"
assert_notified "(exit 126)"
assert_clean_work

# A terminal that exits successfully without running the command must be
# reported instead of silently succeeding.
bin="$test_dir/bin-not-started"
new_bin "$bin"
rm -f "$bin/sleep"
cat >"$bin/sleep" <<'EOF'
#!/usr/bin/bash
exit 0
EOF
cat >"$bin/alacritty" <<'EOF'
#!/usr/bin/bash
exit 0
EOF
chmod 755 "$bin/sleep" "$bin/alacritty"
reset_test_state
marker="$test_dir/marker-not-started"
rc=0
run_helper "$bin" "$(write_marker_cmd "$marker" not-started)" || rc=$?
[[ "$rc" -eq 3 ]] || {
    echo "expected exit 3 for unstarted command, got $rc" >&2
    exit 1
}
[[ ! -e "$marker" ]]
assert_notified "Command not started"
assert_clean_work

# Closing the terminal while the command is running is reported as an
# unfinished command.
bin="$test_dir/bin-unfinished"
new_bin "$bin"
cat >"$bin/alacritty" <<'EOF'
#!/usr/bin/bash
script="${@: -1}"
started="${script%/*}/started"
( exec /usr/bin/bash "$script" ) &
pid=$!
for ((i = 0; i < 100; i++)); do
    [[ -s "$started" ]] && break
    sleep 0.02
done
kill -KILL "$pid" 2>/dev/null || true
wait "$pid" 2>/dev/null || true
exit 0
EOF
chmod 755 "$bin/alacritty"
reset_test_state
marker="$test_dir/marker-unfinished"
rc=0
run_helper "$bin" "sleep 0.5; $(write_marker_cmd "$marker" unfinished)" || rc=$?
[[ "$rc" -eq 3 ]] || {
    echo "expected exit 3 for unfinished command, got $rc" >&2
    exit 1
}
[[ ! -e "$marker" ]]
assert_notified "Command did not finish"
assert_clean_work

# A custom launcher passed with -s must still receive the generated script.
bin="$test_dir/bin-launcher"
new_bin "$bin"
cat >"$bin/alacritty" <<'EOF'
#!/usr/bin/bash
exec "${@:2}"
EOF
cat >"$bin/pkexec" <<'EOF'
#!/usr/bin/bash
printf '%s\n' pkexec >>"$TERMINAL_LOG"
exec "$@"
EOF
chmod 755 "$bin/alacritty" "$bin/pkexec"
reset_test_state
marker="$test_dir/marker-launcher"
run_helper "$bin" -s "pkexec bash" "$(write_marker_cmd "$marker" launcher-ok)" || {
    echo "custom launcher test failed" >&2
    cat "$test_dir/stderr" >&2
    exit 1
}
assert_file_contains "$marker" launcher-ok
assert_file_contains "$terminal_log" pkexec
assert_clean_work

# Quoting must survive spaces and quotes in TMPDIR, including through
# rootshell.sh on the escalated launcher path.
bin="$test_dir/bin-weird-tmp"
new_bin "$bin"
cat >"$bin/alacritty" <<'EOF'
#!/usr/bin/bash
exec "${@:2}"
EOF
chmod 755 "$bin/alacritty"
saved_work="$work"
work="$test_dir/weird work 'q"
reset_test_state
marker="$test_dir/marker-weird-default"
run_helper "$bin" "$(write_marker_cmd "$marker" weird-ok)" || {
    echo "weird TMPDIR default launcher test failed" >&2
    cat "$test_dir/stderr" >&2
    exit 1
}
assert_file_contains "$marker" weird-ok
assert_clean_work
ln -s "$repo_dir/src/scripts/rootshell.sh" "$bin/rootshell.sh"
reset_test_state
marker="$test_dir/marker-weird-rootshell"
run_helper "$bin" -s "bash rootshell.sh" \
    "$(write_marker_cmd "$marker" rootshell-ok)" || {
    echo "weird TMPDIR rootshell test failed" >&2
    cat "$test_dir/stderr" >&2
    exit 1
}
assert_file_contains "$marker" rootshell-ok
assert_clean_work
work="$saved_work"

# Without any terminal, the helper exits with status 1 and cleans up.
bin="$test_dir/bin-no-terminal"
new_bin "$bin"
reset_test_state
rc=0
run_helper "$bin" "true" || rc=$?
[[ "$rc" -eq 1 ]] || {
    echo "expected exit 1 without a terminal, got $rc" >&2
    exit 1
}
assert_notified "No terminal installed"
assert_clean_work

echo "terminal-helper tests passed"
