# Test Lifecycle

## Execution Order

```
setup_suite          # Once per bats invocation (all files)
  setup_file         # Once per .bats file
    setup            # Before each @test
      @test          # The test
    bats::on_failure # On failure — runs in any hook or test
    teardown         # After each @test (even on failure, ERREXIT disabled)
  teardown_file      # Once per .bats file (even on failure)
teardown_suite       # Once per bats invocation (even on failure)
```

## Where Each Is Defined

| Hook | Defined In | Function Name |
|------|-----------|---------------|
| `setup_suite` | `setup_suite.bash` (separate file) | `setup_suite()` |
| `teardown_suite` | `setup_suite.bash` (same file) | `teardown_suite()` |
| `setup_file` | The `.bats` file itself | `setup_file()` |
| `teardown_file` | The `.bats` file itself | `teardown_file()` |
| `setup` | The `.bats` file itself | `setup()` |
| `teardown` | The `.bats` file itself | `teardown()` |

BATS looks for `setup_suite.bash` in the **directory of the first `.bats` file** passed on the command line (not the directory where `bats` was invoked). It **must** define a `setup_suite()` function — BATS errors out if the file exists but the function is not defined. Its location can be overridden with the `--setup-suite-file` CLI flag.

## Scoping Rules

- Variables exported in `setup_file` are visible in `setup`, `@test`, `teardown`, and `teardown_file`
- Variables set (not exported) in `setup` are visible in the `@test` and `teardown` of that test
- Each `@test` runs in its own subshell — variable changes in one test do not affect others

## Teardown Guarantees

`teardown` and `teardown_file` **always run**, even when the test or setup fails (including skipped tests). Use them for cleanup.

**Important:** `teardown` runs with ERREXIT (`set -e`) **disabled**. Failing commands inside `teardown` will not abort it early. However, a **nonzero return code** from `teardown` itself will **fail the test**. Guard cleanup commands that may fail:

```bash
teardown() {
    rm -f "$TEMP_FILE" || true          # Don't let cleanup failures fail the test
    podman rm -f "$CONTAINER" || true
}
```

### Conditional Cleanup with `$BATS_TEST_COMPLETED`

`$BATS_TEST_COMPLETED` is set to `1` after the test body finishes successfully (before teardown). Use it to preserve artifacts from failed tests:

```bash
teardown() {
    if [[ "${BATS_TEST_COMPLETED:-}" != 1 ]]; then
        echo "Preserving logs for failed test" >&3
        cp "$BATS_TEST_TMPDIR/app.log" /tmp/debug/ 2>/dev/null || true
    fi
}
```

### `bats::on_failure`

Define `bats::on_failure` for diagnostics that run on failure in any lifecycle context (test, setup, teardown, setup_file, etc.). It receives the failing exit status as `$1`:

```bash
bats::on_failure() {
    echo "Test '$BATS_TEST_DESCRIPTION' failed with status $1" >&3
    cat "$BATS_TEST_TMPDIR/debug.log" >&3 2>/dev/null || true
}
```

This hook runs on failure in any lifecycle context (test, setup, teardown, setup_file, etc.). Output to FD3 appears unconditionally. `bats::on_failure` can be redefined anywhere (setup_file, setup, test body, etc.) to provide context-specific diagnostics.

```bash
setup_file() {
    export TEST_CONTAINER="test-$$"
    podman run -d --name "$TEST_CONTAINER" alpine sleep 300
}

teardown_file() {
    podman rm -f "$TEST_CONTAINER" || true
}
```

## Example with All Hooks

```bash
#!/usr/bin/env bats

setup_file() {
    export FIXTURE_DIR="$BATS_FILE_TMPDIR/fixtures"
    mkdir -p "$FIXTURE_DIR"
    echo "shared data" > "$FIXTURE_DIR/data.txt"
}

teardown_file() {
    # BATS_FILE_TMPDIR is auto-cleaned, but external resources need manual cleanup
    :
}

setup() {
    bats_load_library bats-support
    bats_load_library bats-assert
    cd "$BATS_TEST_TMPDIR"
}

teardown() {
    :
}

@test "reads fixture" {
    run cat "$FIXTURE_DIR/data.txt"
    assert_output "shared data"
}

@test "writes to test dir" {
    echo "test" > output.txt
    [ -f output.txt ]
}
```
