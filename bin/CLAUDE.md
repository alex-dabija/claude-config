# Nushell Scripts Guidelines

This directory contains Nushell scripts for automation tasks.

## Script Structure

### File Header
```nushell
#!/usr/bin/env nu

# Brief description of what this script does
```

### Function Ordering
Use **caller-first** order - high-level orchestration at top, implementation details at bottom:

1. `main` - Entry point with configuration
2. Mid-level orchestration functions
3. Leaf/utility functions

### Single Responsibility
Each function should have one clear purpose. Break large functions into smaller, focused ones.

## Naming Conventions

- **Files**: `kebab-case.nu` (e.g., `update.nu`, `sync-config.nu`)
- **Functions**: `kebab-case` (e.g., `sync-repo`, `print-header`)
- **Variables**: `snake_case` (e.g., `base_dir`, `temp_dir`)

## Type Annotations

Always annotate function parameters:

```nushell
def my-function [name: string, count: int] {
    # ...
}
```

For return types:
```nushell
def get-value [key: string]: nothing -> string {
    # ...
}
```

## Output Formatting

Use ANSI colors consistently:

| Color | Usage |
|-------|-------|
| `green_bold` | Success indicators (checkmarks) |
| `red_bold` | Error indicators (X marks) |
| `cyan` | Paths, URLs, important values |
| `cyan_bold` | Section headers |
| `yellow` | Warnings, missing items |
| `magenta_bold` | Major section dividers |
| `dark_gray` | Dimmed/secondary info |

### Example Usage
```nushell
print $"  (ansi green_bold)✓(ansi reset) Success: (ansi cyan)($path)(ansi reset)"
print $"  (ansi red_bold)✗(ansi reset) Error: (ansi yellow)($message)(ansi reset)"
print $"\n(ansi cyan_bold)Processing...(ansi reset)"
```

## Configuration

Place declarative configuration at the top of `main`:

```nushell
def main [] {
    # ============================================================================
    # CONFIGURATION
    # ============================================================================
    let items = [
        { name: "item1", value: "value1" }
        { name: "item2", value: "value2" }
    ]
    # ============================================================================

    # ... rest of main
}
```

## Error Handling

- Check command success with `$env.LAST_EXIT_CODE? | default 0`
- Clean up resources (temp directories) on failure
- Use `return` or `continue` to skip failed items, not `exit` (unless fatal)
- Print clear error messages with red formatting

```nushell
if ($env.LAST_EXIT_CODE? | default 0) != 0 {
    print $"(ansi red_bold)Error:(ansi reset) Operation failed"
    rm -rf $temp_dir
    return
}
```

## Script Template

```nushell
#!/usr/bin/env nu

# Description of what this script does

def main [] {
    # ============================================================================
    # CONFIGURATION
    # ============================================================================
    let config = [
        # configuration items
    ]
    # ============================================================================

    for item in $config {
        process-item $item
    }

    print $"\n(ansi green_bold)Complete!(ansi reset)\n"
}

def process-item [item: record] {
    # Mid-level orchestration
}

def helper-function [param: string] {
    # Leaf function implementation
}
```
