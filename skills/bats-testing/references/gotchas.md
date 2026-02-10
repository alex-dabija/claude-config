# Common Gotchas

## Skipping Tests

### Basic skip

```bash
@test "requires network" {
    skip "not implemented yet"
    run curl http://example.com
}
```

### Conditional skip

```bash
@test "linux only" {
    [[ "$(uname)" == "Linux" ]] || skip "Linux required"
    run my_linux_command
    assert_success
}

@test "needs jq" {
    command -v jq >/dev/null || skip "jq not installed"
    run jq --version
    assert_success
}
```

Skipped tests show as "skipped" in output and do not count as failures. Note that `setup` and `teardown` **still run** for skipped tests — `skip` only prevents the remainder of the current function from executing.

## Unconditional Output with FD3

BATS captures stdout/stderr. To print output unconditionally (even on success), write to file descriptor 3:

```bash
@test "debug info" {
    echo "This goes to FD3 and always appears in output" >&3
    run my_command
    assert_success
}
```

FD3 output appears in TAP and pretty-printed output regardless of test result.

## Retries (Flaky Tests)

Set `BATS_TEST_RETRIES` to retry failing tests:

```bash
setup() {
    BATS_TEST_RETRIES=2    # Retry up to 2 times (3 attempts total)
}

@test "flaky network call" {
    run curl -sf http://example.com
    assert_success
}
```

Inside the test, `$BATS_TEST_TRY_NUMBER` gives the current attempt (1-based). Reset state on retries to avoid contamination from previous attempts:

```bash
setup() {
    BATS_TEST_RETRIES=2
    if (( BATS_TEST_TRY_NUMBER > 1 )); then
        rm -rf "$BATS_TEST_TMPDIR/workdir"
    fi
    mkdir -p "$BATS_TEST_TMPDIR/workdir"
}
```

## Timeouts

Set `BATS_TEST_TIMEOUT` to limit test duration (in seconds):

```bash
# The timeout value is read before setup() begins — updates in setup() or @test have no effect.
# The latest useful place to set it is setup_file().
setup_file() {
    export BATS_TEST_TIMEOUT=10
}

@test "must finish quickly" {
    run slow_command
    assert_success
}
```

The test is killed and marked as failed if it exceeds the timeout. Inside `teardown`, `$BATS_TIMED_OUT` is set when the test was killed due to a timeout — use this to distinguish timeout failures from normal failures:

```bash
teardown() {
    if [[ "${BATS_TIMED_OUT-}" == 1 ]]; then
        # Kill background processes that may have caused the timeout
        kill %1 2>/dev/null || true
    fi
    rm -rf "$BATS_TEST_TMPDIR/workdir"
}
```

## Alternative Test Syntax

Besides the `@test` annotation, BATS supports a function-based syntax:

```bash
function test_my_feature { # @test
    run my_command
    assert_success
}
```

The `# @test` comment at the end of the function declaration marks it as a test. The function name becomes the test description (underscores are preserved).

## Negated Commands and `set -e`

BATS runs tests with `set -e`. Negated commands (`!`) disable `set -e` for the entire pipeline per POSIX spec:

```bash
# BAD: set -e is disabled for inner_cmd, won't catch failures properly
@test "negation trap" {
    ! inner_cmd    # If inner_cmd succeeds, test fails — but set -e weirdness
}

# GOOD: use run
@test "expect failure" {
    run ! my_command       # Assert any non-zero exit code
    # or
    run -1 my_command      # Assert exit code is exactly 1 (not the same as !)
}
```

## Pipes with `run`

`run` treats everything after it as a single command. Pipes don't work:

```bash
# BAD: bash parses the pipe as a shell operator, so run only receives
# "my_command" and grep runs as a separate pipeline stage with no input from run
run my_command | grep "pattern"

# GOOD: use bats_pipe (requires BATS >= 1.10.0)
run bats_pipe my_command \| grep "pattern"

# GOOD: use a wrapper function
_filtered() { my_command | grep "pattern"; }
run _filtered

# GOOD: use bash -c
run bash -c 'my_command | grep "pattern"'
```

## File Evaluation Count (N+1)

BATS evaluates each `.bats` file once for parsing plus once per `@test`. Free code (outside functions) runs every time. Avoid expensive operations in free code:

```bash
# BAD: runs N+1 times where N is number of tests
EXPENSIVE_RESULT="$(slow_command)"

# GOOD: run once in setup_file
setup_file() {
    export EXPENSIVE_RESULT="$(slow_command)"
}
```

## `declare` Scope in Loaded Files

`declare` without `-g` inside a function creates a local variable:

```bash
# In helper.bash — variable won't be visible in tests
my_helper_init() {
    declare MY_VAR="value"     # Local to my_helper_init
    declare -g MY_VAR="value"  # Visible globally
}
```

## Bash `[[ ]]` / `(( ))` and `set -e`

In Bash 3.2, `[[ ]]` and `(( ))` compound commands don't trigger `set -e` on failure inside certain constructs. Append `|| false` to force failure:

```bash
# May not fail the test in Bash 3.2
[[ "$output" =~ expected ]]
(( count > 0 ))

# Always fails correctly
[[ "$output" =~ expected ]] || false
(( count > 0 )) || false
```

In Bash 4.1+, this is fixed for `[[ ]]`. The behavior of `(( ))` with `set -e` varies across Bash versions and contexts — the conservative/portable approach is to always append `|| false` for arithmetic tests regardless of your Bash version.

## `skip` in Lifecycle Hooks

- `skip` in `setup()` — skips the current test (test body does not run, teardown still runs)
- `skip` in `setup_file()` — skips **all tests** in the file
- `skip` in `teardown()` — marks the test as skipped even if it already passed/failed (avoid this)
- `skip` cannot be used in `teardown_file()` or `setup_suite()`

## Free Code Output Pollutes TAP

Output (stdout) from free code (outside functions) goes directly into the TAP stream and can corrupt parsers. Always redirect free-code output to stderr:

```bash
# BAD: breaks TAP output
echo "loading helpers..."

# GOOD: redirect to stderr
echo "loading helpers..." >&2
```

## `bats_require_minimum_version`

Guard against missing features:

```bash
bats_require_minimum_version 1.12.0
```

Can be placed anywhere: free code, `setup_file()`, `setup()`, or inside a test. Place it before any code that depends on the required version. Note: `bats_require_minimum_version` itself requires BATS >= 1.7.0.

## Warnings System

BATS emits built-in warnings for common mistakes:

| Warning | Meaning |
|---------|---------|
| **BW01** | `run`'s command exited 127 (command not found) without an explicit exit code check |
| **BW02** | A feature requires a minimum BATS version but `bats_require_minimum_version` was not called |
| **BW03** | `setup_suite` is visible to a test file but was not loaded via `setup_suite.bash` |

## Formatting with `shfmt`

`shfmt` supports `.bats` files since version 3.2.0:

```bash
shfmt -ln bats -w test/
```

## Avoid `source`ing Files with Errors in Free Code

`source`ing files that contain errors in free code (outside functions) or inside `setup_file` can cause hard-to-diagnose BATS failures. Prefer `source`ing inside `setup` or test functions.

## Working Directory

The working directory inside tests is the directory where `bats` was invoked, not the directory containing the `.bats` file. Use `$BATS_TEST_DIRNAME` to reference files relative to the test file.

## Cleaning Up Stack Traces with `bats_add_debug_exclude_path`

Helper libraries can pollute stack traces with internal frames. Use `bats_add_debug_exclude_path` to exclude paths from BATS stack traces:

```bash
# In your helper library's load.bash
bats_add_debug_exclude_path "$BATS_LIB_PATH/my-helpers"
```

This keeps stack traces focused on test code rather than helper internals.

## Loop-Based Test Generation

BATS does not support dynamic test generation via loops. The `@test` keyword is parsed statically — placing it inside a loop just redefines the same test function repeatedly, and only the last iteration survives:

```bash
# BAD: only the last iteration's test exists
for i in 1 2 3; do
    @test "test $i" {
        run my_command "$i"
        assert_success
    }
done

# GOOD: write each test explicitly, or generate .bats files externally
@test "test 1" { run my_command 1; assert_success; }
@test "test 2" { run my_command 2; assert_success; }
@test "test 3" { run my_command 3; assert_success; }
```

## No Parameter Passing to `.bats` Files

BATS does not support passing CLI arguments to `.bats` files. Use environment variables instead:

```bash
# BAD: extra args are ignored or cause errors
bats test/my_test.bats -- --my-flag

# GOOD: pass configuration via environment
MY_FLAG=1 bats test/my_test.bats
```

## `load` in Free Code

Avoid calling `load` in free code (outside functions). Due to the N+1 evaluation model, `load` in free code runs once per test plus once for parsing, re-sourcing the helper file each time. Place `load` calls inside `setup()` (per-test helpers) or `setup_file()` (per-file helpers):

```bash
# BAD: helper loaded N+1 times
load test_helper

# GOOD: loaded once per test
setup() {
    load test_helper
}

# GOOD: loaded once per file
setup_file() {
    load test_helper
}
```

## Prefer Assertion Libraries Over Raw Comparisons

Assertion libraries (`bats-assert`) print diagnostic output on failure, while raw `[ "$status" -eq 0 ]` comparisons produce no output. Prefer `assert_success` over `[ "$status" -eq 0 ]`.
