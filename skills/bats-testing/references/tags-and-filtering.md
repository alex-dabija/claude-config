# Tags and Filtering

## Defining Tags

### Per-test tags

```bash
# bats test_tags=integration, slow
@test "heavy test" {
    ...
}
```

### Per-file tags (apply to all tests in the file)

```bash
# bats file_tags=integration
```

Place `file_tags` as a comment in free code (outside functions). `file_tags` can appear multiple times in a file — each directive **overrides** (not appends to) the previous one and applies to all subsequent tests:

```bash
# bats file_tags=integration
@test "tagged integration" { ... }

# bats file_tags=unit
@test "tagged unit, not integration" { ... }

# bats file_tags=
@test "untagged" { ... }
```

To clear inherited file tags (e.g., from a wrapper), use an empty tag list:

```bash
# bats file_tags=
```

## Tag Naming

- Alphanumeric, hyphens, underscores, colons
- Use colon namespacing for organization: `db:postgres`, `api:auth`
- Reserved prefix: `bats:` (for BATS built-in tags)

## Filtering with `--filter-tags`

```bash
# AND: comma-separated within one --filter-tags
bats --filter-tags "integration,slow" test/

# NOT: prefix with !
bats --filter-tags "!slow" test/

# OR: multiple --filter-tags flags
bats --filter-tags "unit" --filter-tags "fast" test/
```

Semantics:
- Within one `--filter-tags`: all tags must match (AND)
- Across multiple `--filter-tags`: any group can match (OR)
- `!tag` excludes tests with that tag
- An empty tag list (`--filter-tags ""`) matches only **untagged** tests

## Focus Mode: `bats:focus`

```bash
# bats test_tags=bats:focus
@test "only this runs" {
    ...
}
```

When any test has the `bats:focus` tag, **only focused tests run**. All others are skipped. Useful for debugging.

**CI safety:** `bats:focus` always overrides the exit code to 1, even when all focused tests pass. This is a safety net to prevent accidentally committing focused tests. Set `BATS_NO_FAIL_FOCUS_RUN=1` to disable this override (not recommended in CI).

## Status Filtering

BATS automatically writes run logs to `.bats/run-logs/` in the test suite directory. Use `--filter-status` to re-run tests by their last result:

```bash
# Re-run only failed tests
bats --filter-status failed test/

# Re-run missed (not yet run) tests
bats --filter-status missed test/
```

## Name Filtering

```bash
# Filter by test name regex
bats --filter "server.*start" test/
```
