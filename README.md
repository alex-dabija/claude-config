# Claude Code Configuration

Repository for managing Claude Code configuration including skills, commands, agents, hooks, and other customizations.

## Contents

- `skills/` - Custom Claude Code skills
- `commands/` - Slash commands and prompts
- `bin/` - Automation scripts (Nushell)

## Syncing

This repository syncs content from external git repositories. To update:

```bash
nu bin/sync.nu
```

### What Gets Synced

Currently syncs from `git@github.com:glittercowboy/taches-cc-resources.git`:

**Directories:**
- `skills/create-agent-skills`
- `commands/create-slash-commands`

**Files:**
- `commands/heal-skill.md`
- `commands/run-prompt.md`

## Requirements

- [Nushell](https://www.nushell.sh/) installed
- Git SSH access to source repositories

## Adding New Sources

Edit the configuration in `bin/sync.nu` to add repositories:

```nushell
let repos = [
    {
        url: "git@github.com:user/repo.git"
        directories: [
            "path/to/dir"
        ]
        files: [
            "path/to/file.md"
        ]
    }
]
```
