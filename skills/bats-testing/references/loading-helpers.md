# Loading Helpers

## `load` — Relative to Test File

```bash
# Loads ./test_helper.bash (relative to the .bats file)
load test_helper

# Loads ./helpers/common.bash
load helpers/common
```

- Resolution order: tries `<path>.bash` first, then `<path>` without extension. **Extension-less resolution is supported but not preferred** — always specify the `.bash` extension explicitly.
- Path is relative to the directory containing the `.bats` file
- File is sourced into the current shell
- Fallback: if the **original argument** (not the resolved path) is not found as a file relative to the test, `load` searches `$PATH` via `type -P`
- `load` is designed for `.bash` files. To load `.sh` files, use `source` directly.

### `bats_load_safe`

Same as `load` but returns non-zero instead of failing the test if the file doesn't exist:

```bash
bats_load_safe optional_helper || true
```

## `bats_load_library` — From `BATS_LIB_PATH`

```bash
bats_load_library bats-support
bats_load_library bats-assert
bats_load_library bats-file
```

Search order for each directory in `BATS_LIB_PATH` (colon-separated):
1. `$dir/$name` as a file directly
2. `$dir/$name/load.bash`

Set `BATS_LIB_PATH` to wherever libraries are installed:

```bash
export BATS_LIB_PATH="/usr/lib/bats"
```

## Common Libraries

| Library | Provides |
|---------|----------|
| **bats-support** | Error output formatting, prerequisite for assert/file |
| **bats-assert** | `assert_success`, `assert_failure`, `assert_output`, `assert_line`, `refute_output`, `refute_line` |
| **bats-file** | `assert_file_exists`, `assert_dir_exists`, `assert_symlink_to`, `assert_file_contains` |
| **bats-detik** | `try`, `verify` — retry assertions with timeout (useful for async/K8s testing) |
| **bats-mock** | `stub`, `unstub` — mock/stub external commands (two implementations: `grayhemp/bats-mock`, `jasonkarns/bats-mock`) |

Always load `bats-support` before `bats-assert` or `bats-file`.

Note: `bats_require_minimum_version` is a **bats-core built-in**, not part of bats-support.

### `bats_load_library_safe`

Like `bats_load_library` but returns non-zero instead of failing the test if the library isn't found:

```bash
bats_load_library_safe bats-file || skip "bats-file not available"
```

## Avoid `load` in Free Code

Do not call `load` in free code (outside functions). BATS evaluates each file N+1 times (once for parsing plus once per test), so `load` in free code re-sources the helper every time. Use `setup()` or `setup_file()` instead. See the [gotchas reference](gotchas.md#load-in-free-code) for details.

## `declare` Scope Gotcha

When a helper file is loaded via `load` or `bats_load_library`, `source` runs within BATS's internal load functions. `declare` (without `-g`) inside the sourced file creates a variable scoped to that function chain, not a global. Use `declare -g` or plain assignment for variables that need to be visible in tests:

```bash
# In helper file — BAD:
declare MY_VAR="value"    # Local to the function scope source runs in

# In helper file — GOOD:
declare -g MY_VAR="value" # Global
MY_VAR="value"            # Also global
```
