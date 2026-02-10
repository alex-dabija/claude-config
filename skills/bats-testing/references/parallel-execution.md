# Parallel Execution

## Enabling

```bash
# Run with N parallel jobs
# Requires: GNU parallel (or rush since BATS 1.10.0), plus flock (Linux) or shlock (macOS) for semaphore locking
bats -j 4 test/
```

Without `-j`, tests run sequentially: one file at a time, one test at a time within each file.

## Two Axes of Parallelism

With `-j N`, BATS parallelizes on **two independent axes**:

1. **Across files** — multiple `.bats` files run concurrently
2. **Within files** — multiple `@test` blocks within a single file run concurrently

Both are enabled by default when `-j` is used.

## Disabling Within-File Parallelism

Set at the top of a `.bats` file, **outside any function** (free code):

```bash
BATS_NO_PARALLELIZE_WITHIN_FILE=true
```

This can be set in free code or in `setup_file()`. Tests in this file still run in parallel with other files, but tests within this file run sequentially.

## Disabling Across-File Parallelism

There is no per-test or per-file tag to disable across-file parallelism. Use the CLI flag:

```bash
bats -j 4 --no-parallelize-across-files test/
```

This runs all files sequentially but still parallelizes tests within each file.

## Test Isolation Requirements

When running in parallel, each test executes in its own subshell. Tests **must not**:

- Share mutable state through files without coordination
- Rely on execution order
- Use fixed port numbers or container names (use `$BATS_TEST_NAME` or `$BATS_SUITE_TEST_NUMBER` to salt)
- Assume exclusive access to external resources

### Pattern: Unique Resource Names

```bash
@test "start server" {
    local port=$((10000 + BATS_SUITE_TEST_NUMBER))
    run start_server --port "$port"
    assert_success
}
```

### Pattern: Per-Test Working Directory

```bash
setup() {
    cd "$BATS_TEST_TMPDIR"
}
```

## FD3 Background Process Gotcha

BATS uses file descriptor 3 for internal communication. Background processes that inherit FD3 will cause the test to hang because BATS waits for FD3 to close.

**Problem:**
```bash
@test "background task" {
    some_server &    # Inherits FD3, test hangs
    ...
}
```

**Simple fix — close FD3:**
```bash
@test "background task" {
    some_server 3>&- &    # Close FD3 in background process
    ...
}
```

**Robust fix — close all non-standard FDs:**

Due to BATS and bash internals, FD3 may be duplicated across multiple descriptors. If `3>&-` alone doesn't resolve the hang, close all non-standard FDs:

```bash
close_non_std_fds() {
    local fd
    for fd in /proc/self/fd/*; do
        fd="${fd##*/}"
        if [[ "$fd" -gt 2 ]]; then
            eval "exec ${fd}>&-"
        fi
    done
}

@test "background task" {
    (close_non_std_fds; exec some_server) &    # Run inside the background subshell
    ...
}
```

**Note:** The `/proc/self/fd` approach is Linux-only. On macOS, use `/dev/fd` instead or stick with the `3>&-` approach.

## Output Ordering

With parallel execution, BATS buffers output per file and emits all results for a file once the entire file finishes. Within a file, test results appear in execution order. TAP output remains valid. Verbose mode (`-v`) output may interleave — use `--report-formatter junit` for structured output if needed.

## Debugging Parallel Failures

### CLI Flags

```bash
bats -j 4 --no-parallelize-within-files test/   # Parallel across files only
bats -j 4 --no-parallelize-across-files test/    # Parallel within files only
```

If tests pass sequentially but fail in parallel:

1. Run with `--no-parallelize-within-files` to isolate across-file issues
2. Check for shared mutable state (files, ports, environment)
3. Check for missing FD3 closure on background processes
4. Use `$BATS_TEST_TMPDIR` instead of hardcoded paths
5. Add `--verbose-run` to see individual command output

## Full Example: Parallel-Safe Test File

```bash
#!/usr/bin/env bats

bats_require_minimum_version 1.12.0

setup() {
    bats_load_library bats-support
    bats_load_library bats-assert
    cd "$BATS_TEST_TMPDIR"
}

@test "creates output file" {
    run my_tool --output "$BATS_TEST_TMPDIR/result.txt"
    assert_success
    assert [ -f "$BATS_TEST_TMPDIR/result.txt" ]
}

@test "handles empty input" {
    touch input.txt    # In $BATS_TEST_TMPDIR due to cd in setup
    run my_tool --input input.txt
    assert_success
    assert_output ""
}
```
