# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Overview

This repository manages Claude Code configuration (skills, commands, agents, hooks) by syncing content from external git repositories using Nushell automation scripts, packaged with a Nix flake.

## Commands

```bash
make              # Show available targets
make sync         # Sync content from external repositories
make fmt          # Format Nix files with Alejandra
make check        # Run flake checks
make build        # Build the default package
make clean        # Remove result symlinks
make all          # Run sync, fmt, check, build in sequence
```

## Architecture

### Directory Structure
- `bin/` - Nushell automation scripts
- `skills/` - Claude Code skills (synced from external repos)
- `commands/` - Slash commands and prompts (synced from external repos)
- `nix/` - Flake modules (packages, checks, formatter, overlays)

### Sync System

The sync script (`bin/sync.nu`) manages content synchronization:
- Configuration is defined at the top of `main` in a `repos` list
- Each repo entry specifies: `url`, `directories`, and `files` to sync
- Content is shallow-cloned to temp directories, copied to destinations, then cleaned up

To add new sources, edit the `repos` configuration in `bin/sync.nu`.

### Nix Flake

The flake uses `flake-parts` with modules split across `nix/`:
- `packages.nix` - Default package bundles skills and commands
- `formatter.nix` - Alejandra for Nix formatting
- `checks.nix` - Package validation

## Nushell Script Conventions

When writing or modifying scripts in `bin/`:

### Structure
- Use caller-first ordering: `main` at top, then mid-level functions, then utilities
- Place configuration as a declarative block at the top of `main`

### Naming
- Files: `kebab-case.nu`
- Functions: `kebab-case`
- Variables: `snake_case`

### Type Annotations
Always annotate function parameters and return types:
```nushell
def my-function [name: string, count: int]: nothing -> string {
```

### Output Colors
| Color | Usage |
|-------|-------|
| `green_bold` | Success (checkmarks) |
| `red_bold` | Errors (X marks) |
| `cyan` | Paths, URLs, important values |
| `cyan_bold` | Section headers |
| `yellow` | Warnings |
| `magenta_bold` | Major dividers |
| `dark_gray` | Secondary info |

### Error Handling
- Check exit codes: `if ($env.LAST_EXIT_CODE? | default 0) != 0`
- Clean up temp resources on failure
- Use `return`/`continue` not `exit` for non-fatal errors

## Requirements

- [Nix](https://nixos.org/) with flakes enabled
- [Nushell](https://www.nushell.sh/)
- Git SSH access to source repositories
