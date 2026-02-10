# Temp Directories

## Hierarchy

| Variable | Scope | Lifetime |
|----------|-------|----------|
| `BATS_TMPDIR` | Global | Persistent (system temp, e.g. `/tmp`) |
| `BATS_RUN_TMPDIR` | Entire `bats` invocation | Cleaned after `bats` exits |
| `BATS_SUITE_TMPDIR` | All files in suite | Cleaned after `bats` exits |
| `BATS_FILE_TMPDIR` | All tests in one `.bats` file | Cleaned after `bats` exits |
| `BATS_TEST_TMPDIR` | Single `@test` | Cleaned after `bats` exits |

All temp directories are subdirectories of `BATS_RUN_TMPDIR` and are cleaned together when the entire `bats` run finishes. The "Scope" column indicates which tests can **access** each variable — `BATS_TEST_TMPDIR` is unique per test and `BATS_FILE_TMPDIR` is shared within a file, but both persist on disk until the run ends. Use `--no-tempdir-cleanup` to preserve them for debugging.

## Which to Use

**Per-test scratch space** — `$BATS_TEST_TMPDIR`:
```bash
setup() { cd "$BATS_TEST_TMPDIR"; }

@test "write temp file" {
    echo "data" > output.txt    # Auto-cleaned
}
```

**Shared fixture across tests in a file** — `$BATS_FILE_TMPDIR`:
```bash
setup_file() {
    echo "fixture" > "$BATS_FILE_TMPDIR/shared.txt"
}

@test "read shared fixture" {
    [ -f "$BATS_FILE_TMPDIR/shared.txt" ]
}
```

**Shared across all files** — `$BATS_SUITE_TMPDIR`:
```bash
# In setup_suite.bash
setup_suite() {
    echo "global" > "$BATS_SUITE_TMPDIR/global.txt"
}
```

Prefer the narrowest scope possible. `BATS_TEST_TMPDIR` is always the safest default since it's fully isolated per test.
