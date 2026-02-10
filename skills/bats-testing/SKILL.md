# BATS Testing Skill

Write and maintain tests using the BATS (Bash Automated Testing System) framework.

## When to Use

- Writing new BATS test files (`*.bats`)
- Debugging failing BATS tests
- Adding assertions, lifecycle hooks, or parallel execution to tests
- Working with BATS helper libraries (bats-support, bats-assert, bats-file)

## Minimal Test File Template

```bash
#!/usr/bin/env bats

bats_require_minimum_version 1.12.0

setup() {
    bats_load_library bats-support
    bats_load_library bats-assert
}

@test "example test" {
    run echo "hello"
    assert_success
    assert_output "hello"
}

@test "conditional skip example" {
    command -v jq >/dev/null || skip "jq not installed"
    run jq --version
    assert_success
}
```

## Running Tests

```bash
# Run a single file
bats test/example.bats

# Run a directory
bats test/

# Parallel execution (requires GNU parallel or rush)
bats -j 4 test/

# Filter by tag
bats --filter-tags "tag:name" test/

# Filter by test name regex
bats --filter "pattern" test/

# Show failed tests from previous run
bats --filter-status failed test/

# Useful debugging/output flags
bats --print-output-on-failure test/   # Print output only for failed tests
bats --verbose-run test/               # Print `run` commands as they execute
bats -x test/                          # Trace mode (set -x for run commands)
bats -T test/                          # Show timing for each test
bats -r test/                          # Recurse into subdirectories
bats --gather-test-outputs-in /tmp/log test/  # Collect per-test stdout/stderr

# Output formatting
bats --formatter pretty test/          # Human-readable (default for terminal)
bats --formatter tap test/             # TAP output
bats --formatter tap13 test/           # TAP13 output (structured diagnostics)
bats --formatter junit test/           # JUnit XML output
bats --no-tempdir-cleanup test/        # Keep temp dirs for debugging
bats --count test/                     # Print number of tests without running
bats --show-output-of-passing-tests test/  # Show output even for passing tests
bats --report-formatter junit --output ./results test/  # JUnit XML report

# Code/reference formatting
bats --code-quote-style <style> test/     # Quote style: two-char delimiter string or "custom"
bats --line-reference-format <fmt> test/  # File:line format (comma_line, colon, uri, custom)
bats --setup-suite-file path/to/file test/  # Override setup_suite.bash location

# Custom formatters
bats --formatter /path/to/formatter test/         # Use custom formatter script
bats --report-formatter /path/to/fmt -o dir test/ # Custom report formatter
```

## Key Variables Cheat Sheet

| Variable | Set By | Contains |
|----------|--------|----------|
| `$status` | `run` | Exit code of last `run` command |
| `$output` | `run` | stdout+stderr of last `run` command (merged; trailing newlines stripped by shell) |
| `${lines[@]}` | `run` | `$output` split into array by newline |
| `$BATS_TEST_TMPDIR` | BATS | Per-test temp dir (auto-cleaned) |
| `$BATS_FILE_TMPDIR` | BATS | Per-file temp dir (shared across tests in file) |
| `$BATS_TEST_NAME` | BATS | Function name of current test |
| `$BATS_TEST_DESCRIPTION` | BATS | Description string from `@test` |
| `$BATS_RUN_COMMAND` | `run` | The command string passed to last `run` |
| `$BATS_TEST_FILENAME` | BATS | Full path of the current `.bats` file |
| `$BATS_TEST_DIRNAME` | BATS | Directory of the current `.bats` file |
| `$BATS_TEST_NUMBER` | BATS | 1-based index of current test in file |
| `${BATS_TEST_TAGS[@]}` | BATS | Array of tags for current test |
| `$BATS_VERSION` | BATS | BATS version string |
| `$BATS_TEST_RETRIES` | User | Number of retries for flaky tests |
| `$BATS_TEST_TRY_NUMBER` | BATS | Current attempt number (1-based) |
| `$BATS_TEST_TIMEOUT` | User | Per-test timeout in seconds (must be set before `setup()` runs; set in `setup_file()` or free code) |
| `$BATS_RUN_TMPDIR` | BATS | Per-run temp dir (parent of all other temp dirs) |
| `$BATS_SUITE_TMPDIR` | BATS | Per-suite temp dir (shared across all files in run) |
| `$BATS_SUITE_TEST_NUMBER` | BATS | 1-based index of current test across entire suite |
| `$BATS_TEST_COMPLETED` | BATS | Set to `1` after test body finishes (before teardown) |
| `$BATS_TEST_SKIPPED` | BATS | Non-empty if current test was skipped |
| `${BATS_TEST_NAMES[@]}` | BATS | Array of all test function names in current file |
| `$BATS_TEST_NAME_PREFIX` | User | Prefix prepended to all test descriptions in output |
| `$BATS_FILE_EXTENSION` | User | File extension BATS looks for (default: `bats`) |
| `$BATS_TIMED_OUT` | BATS | Set to `1` in `teardown` when the test was killed by timeout |
| `$BATS_VERBOSE_RUN` | User | When set, `run` auto-prints `$output` |

## Topics

| Topic | Reference |
|-------|-----------|
| Parallel execution | [references/parallel-execution.md](references/parallel-execution.md) |
| The `run` command | [references/run-command.md](references/run-command.md) |
| Test lifecycle hooks | [references/test-lifecycle.md](references/test-lifecycle.md) |
| Tags and filtering | [references/tags-and-filtering.md](references/tags-and-filtering.md) |
| Loading helper libraries | [references/loading-helpers.md](references/loading-helpers.md) |
| Temp directories | [references/temp-directories.md](references/temp-directories.md) |
| Skipping tests | [references/gotchas.md](references/gotchas.md) (skip section) |
| Retries and timeouts | [references/gotchas.md](references/gotchas.md) (retries section) |
| Common gotchas | [references/gotchas.md](references/gotchas.md) |
