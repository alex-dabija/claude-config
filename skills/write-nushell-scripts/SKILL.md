---
name: write-nushell-scripts
description: Expert guidance for writing Nushell scripts following project conventions. Use when creating or updating .nu scripts, working with Nushell automation, or implementing shell scripts in Nushell.
---

<objective>
Write well-structured, maintainable Nushell scripts that follow the established patterns and conventions of this project. This skill ensures consistency in code organization, naming, type safety, error handling, and output formatting across all Nushell automation scripts.
</objective>

<quick_start>
Use this template for new scripts:

```nushell
#!/usr/bin/env nu

# Brief description of what this script does

# Main entry point
def main [] {
    let base_dir = ($env.FILE_PWD | path dirname)

    # ============================================================================
    # CONFIGURATION - Describe what this configures
    # ============================================================================
    let config = [
        # Configuration items here
    ]
    # ============================================================================

    # Main logic here
    for item in $config {
        process-item $item $base_dir
    }

    print $"\n(ansi green_bold)Complete!(ansi reset)\n"
}

# Mid-level functions here (called by main)
def process-item [item: record, base_dir: string] {
    # Implementation
}

# Utility functions at the bottom
def helper-function [value: string]: nothing -> string {
    # Implementation
}
```
</quick_start>

<naming_conventions>
| Element | Convention | Examples |
|---------|------------|----------|
| Files | `kebab-case.nu` | `sync-repos.nu`, `build-docs.nu` |
| Functions | `kebab-case` | `sync-repo`, `print-header`, `clone-repo` |
| Variables | `snake_case` | `temp_dir`, `base_dir`, `file_path` |
| Flags | `--kebab-case` | `--all-caps`, `--output-format` |
| Env vars | `SCREAMING_SNAKE_CASE` | `$env.MY_CONFIG`, `$env.API_KEY` |

**Prefer full words** over abbreviations unless widely recognized:
- ✓ `query-user`, `fetch-data`, `process-file`
- ✗ `qry-usr`, `ftch-dat`, `proc-fl`

**Function names** should be verb-noun or verb-adjective-noun:
- `sync-directory`, `print-repo-header`, `clone-repo`
- NOT: `directory-sync`, `repo-header-print`

**Sub-commands** use kebab-case:
```nushell
def "config set-value" [key: string, value: string] {
def "login basic-auth" [username: string, password: string] {
```
</naming_conventions>

<type_annotations>
Always annotate function parameters and return types:

```nushell
# Parameters only
def sync-directory [temp_dir: string, base_dir: string, dir: string] {

# With return type
def clone-repo [url: string]: nothing -> string {

# Multiple parameters with record type
def sync-repo [repo: record, base_dir: string] {

# Optional parameters with defaults
def process-file [path: string, verbose: bool = false] {
```

Common types: `string`, `int`, `bool`, `list`, `record`, `table`, `any`
</type_annotations>

<formatting_rules>
**Spacing:**
- Single space around pipes: `command | next-command`
- One space after commas in parameters
- No trailing spaces
- Avoid multiple consecutive spaces outside strings

**Records and lists:**
```nushell
# One-line format
{name: "value", count: 10}
[1 2 3 4]  # No commas between list items

# Multi-line format (for >80 chars or nested structures)
[
    {name: "Teresa", age: 24}
    {name: "Thomas", age: 26}
]
```

**Closures:**
```nushell
# One space after pipe in parameters, one before closing brace
{|elt, acc| $elt + $acc }
[1 2 3] | reduce {|elt, acc| $elt + $acc }
```

Use multi-line format when structures exceed 80 characters or contain nested elements.
</formatting_rules>

<flags_conventions>
Use kebab-case for flags (dashes convert to underscores when accessed):

```nushell
def greet [
    name: string
    --all-caps        # Accessed as $all_caps
    --output-format: string = "text"  # Accessed as $output_format
] {
    let result = if $all_caps { $name | str upcase } else { $name }
    # ...
}
```

Provide both short and long flag versions when appropriate:
```nushell
def fetch-data [
    --verbose (-v)    # Short: -v, Long: --verbose
    --output (-o): string
] {
```

Limit positional parameters to 2 or fewer; use flags for additional inputs.
</flags_conventions>

<output_formatting>
Use consistent ANSI colors for terminal output:

| Color | Usage | Example |
|-------|-------|---------|
| `green_bold` | Success messages, checkmarks | `(ansi green_bold)✓(ansi reset)` |
| `red_bold` | Errors, X marks | `(ansi red_bold)✗(ansi reset)` |
| `cyan` | Paths, URLs, important values | `(ansi cyan)($path)(ansi reset)` |
| `cyan_bold` | Section headers | `(ansi cyan_bold)Processing...(ansi reset)` |
| `yellow` | Warnings, missing items | `(ansi yellow)($warning)(ansi reset)` |
| `magenta_bold` | Major dividers | `(ansi magenta_bold)════════(ansi reset)` |
| `dark_gray` | Secondary/dimmed info | `(ansi dark_gray)($info)(ansi reset)` |

Common patterns:

```nushell
# Success message
print $"  (ansi green_bold)✓(ansi reset) Completed: (ansi cyan)($item)(ansi reset)"

# Error message
print $"  (ansi red_bold)✗(ansi reset) Failed: (ansi yellow)($item)(ansi reset)"

# Section header
print $"\n(ansi cyan_bold)Processing items...(ansi reset)"

# Major divider
print $"\n(ansi magenta_bold)════════════════════════════════════════════════════════════════(ansi reset)"
print $"(ansi magenta_bold)Section:(ansi reset) (ansi cyan)($title)(ansi reset)"
print $"(ansi magenta_bold)════════════════════════════════════════════════════════════════(ansi reset)"
```
</output_formatting>

<error_handling>
Check exit codes after external commands:

```nushell
git clone --depth 1 $url $temp_dir

if ($env.LAST_EXIT_CODE? | default 0) != 0 {
    print $"(ansi red_bold)Error:(ansi reset) Failed to clone repository"
    rm -rf $temp_dir  # Clean up resources
    return ""         # Return empty/default value
}
```

Key principles:
- Always clean up temporary resources on failure
- Use `return` or `continue` for non-fatal errors, not `exit`
- Check `$env.LAST_EXIT_CODE? | default 0` (the `?` handles missing env var)
- Return meaningful default values (empty string, empty list, false)
</error_handling>

<common_patterns>
**Path operations:**
```nushell
let src = ($temp_dir | path join $dir)
let dest_parent = ($dest | path dirname)

if ($src | path exists) {
    mkdir $dest_parent
    cp -r $src $dest
}
```

**Iterating with conditions:**
```nushell
if ($repo.directories | length) > 0 {
    for dir in $repo.directories {
        sync-directory $temp_dir $base_dir $dir
    }
}
```

**Temporary files:**
```nushell
let temp_dir = (mktemp -d)
# ... do work ...
rm -rf $temp_dir  # Always cleanup
```

**String interpolation with ANSI:**
```nushell
print $"Processing: (ansi cyan)($item)(ansi reset)"
```

**Working with records:**
```nushell
let config = {
    url: "https://example.com"
    timeout: 30
}
print $config.url
```

**Checking if empty:**
```nushell
if ($result | is-empty) {
    return
}
```

**Command with flags (prefer over many positional params):**
```nushell
def process-data [
    source: string           # Positional 1
    destination: string      # Positional 2 (max recommended)
    --verbose (-v)           # Additional options as flags
    --format (-f): string = "json"
] {
```

**Document exported commands:**
```nushell
# Sync files from source to destination directory
# Returns the number of files synced
def sync-files [source: string, dest: string]: nothing -> int {
```
</common_patterns>

<code_organization>
Follow caller-first ordering:

1. **`main`** at the top - entry point with configuration block
2. **Mid-level functions** - called directly by main
3. **Utility functions** - called by mid-level functions

Each function should have a single responsibility. Extract repeated logic into utility functions.

Configuration block format:
```nushell
# ============================================================================
# CONFIGURATION - Description of what this configures
# ============================================================================
let items = [
    # Items here
]
# ============================================================================
```
</code_organization>

<anti_patterns>
Avoid these common mistakes:

- Using `exit` instead of `return`/`continue` for recoverable errors
- Forgetting to clean up temporary files on error paths
- Missing type annotations on function parameters
- Using camelCase or PascalCase for variables (use snake_case)
- Using underscores in flag names (`--all_caps` instead of `--all-caps`)
- More than 2 positional parameters (use flags instead)
- Multiple consecutive spaces outside strings
- Trailing spaces on lines
- Putting utility functions before the functions that call them
- Hardcoding paths instead of using `$env.FILE_PWD` or parameters
- Forgetting `(ansi reset)` after colored output
- Not checking `$env.LAST_EXIT_CODE?` after external commands
- Using abbreviated names (`qry_usr` instead of `query_user`)
- Undocumented exported commands
</anti_patterns>

<success_criteria>
A well-written Nushell script should:

- [ ] Start with shebang `#!/usr/bin/env nu` and description comment
- [ ] Have `main` function at the top with configuration block
- [ ] Follow caller-first ordering for all functions
- [ ] Use `kebab-case` for files and functions
- [ ] Use `snake_case` for variables
- [ ] Include type annotations on all function parameters
- [ ] Include return type annotations where applicable
- [ ] Use consistent color scheme for output
- [ ] Check exit codes after external commands
- [ ] Clean up temporary resources on all code paths
- [ ] Use `return`/`continue` not `exit` for error handling
- [ ] Limit positional parameters to 2 or fewer
- [ ] Document exported commands with comments
</success_criteria>

<references>
Based on the official Nushell style guide: https://www.nushell.sh/book/style_guide.html
</references>
