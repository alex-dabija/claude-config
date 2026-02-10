# The `run` Command

## Basic Usage

```bash
@test "basic run" {
    run my_command arg1 arg2
    # Populates: $status, $output, ${lines[@]}
    assert_success
    assert_output "expected"
    assert_line --index 0 "first line"
}
```

`run` executes the command in a subshell and captures its exit code, stdout, and stderr (merged by default). The test continues regardless of the command's exit code.

## Status Flags

### Expected exit code: `-N`

```bash
run -0 my_command    # Assert exit code 0 (same as assert_success)
run -1 my_command    # Assert exit code 1
run -127 my_command  # Assert exit code 127
```

If the actual exit code differs, the test fails immediately.

### Expected failure: `!`

```bash
run ! my_command     # Assert non-zero exit code (any failure)
```

## Output Flags

### `--keep-empty-lines`

By default, trailing newlines are stripped from `$output` (standard shell command-substitution behavior) and trailing empty entries are stripped from `${lines[@]}`. This flag preserves them, except that the final terminating newline is still normalized away (so `printf 'a\n'` produces 1 line, not 2, but `printf 'a\n\n'` produces 2 lines — one non-empty, one empty).

```bash
run --keep-empty-lines my_command
```

### `--separate-stderr`

Captures stderr separately into `$stderr` and `${stderr_lines[@]}`:

```bash
run --separate-stderr my_command
[ "$stderr" = "warning message" ]
```

Without this flag, stderr is merged into stdout in `$output`.

## When NOT to Use `run`

If you just need a command to succeed and don't need to inspect output, call it directly. Under `set -e` (BATS default), the test fails immediately on non-zero exit:

```bash
@test "direct call" {
    my_command arg1    # Fails test if exit code != 0
    other_command      # Only runs if above succeeded
}
```

Use `run` when you need to:
- Check a specific exit code
- Assert on output content
- Allow the command to fail without stopping the test

## Piped Commands with `bats_pipe`

`run` cannot handle pipes directly. Use `bats_pipe`:

```bash
bats_require_minimum_version 1.10.0

@test "piped commands" {
    run bats_pipe my_command \| grep "pattern" \| wc -l
    assert_success
    assert_output "3"
}
```

Note: pipe characters must be escaped as `\|`.

By default, `bats_pipe` uses pipefail semantics: `$status` is the exit code of the last command with a non-zero exit code, or 0 if all commands succeed. Use `--returned-status=N` to capture the exit code of the Nth command (0-indexed) instead:

```bash
run bats_pipe --returned-status=0 failing_cmd \| grep "pattern"
# $status is now the exit code of failing_cmd, not grep

# Negative indexing counts from the end (-1 = last, -2 = second-to-last)
run bats_pipe --returned-status=-2 cmd1 \| cmd2 \| cmd3
# $status is the exit code of cmd2
```

## `$BATS_RUN_COMMAND`

After `run`, `$BATS_RUN_COMMAND` contains the command string that was executed. Useful for diagnostic messages:

```bash
@test "check command" {
    run my_tool --flag
    assert_success || echo "Failed command: $BATS_RUN_COMMAND"
}
```

## Commands Starting with `-`

If the command passed to `run` starts with a dash, use `--` to prevent it from being parsed as a `run` flag:

```bash
run -- -my-dashed-command arg1
run -0 -- -my-dashed-command arg1
```

## Subshell Gotcha

`run` executes in a subshell. Variable assignments inside the `run` command do not affect the test's environment:

```bash
@test "subshell trap" {
    MY_VAR="before"
    run bash -c 'MY_VAR=after; echo $MY_VAR'
    # $output is "after" but $MY_VAR is still "before" in the test
    [ "$MY_VAR" = "before" ]
}
```
