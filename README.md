# Claude Code Configuration

Repository for managing Claude Code configuration including skills, commands, agents, hooks, and other customizations.

## Contents

- `skills/` - Custom Claude Code skills
- `commands/` - Slash commands and prompts
- `bin/` - Automation scripts (Nushell)

### External Sources

- `skills/cartographer/` — from [cartographer-project/cartographer](https://github.com/cartographer-project/cartographer) (manually managed, not synced via `sync.nu`)
- `skills/create-*`, `commands/` — from [`glittercowboy/taches-cc-resources`](https://github.com/glittercowboy/taches-cc-resources) (synced via `sync.nu`)

## Syncing

This repository syncs content from external git repositories. To update:

```bash
nu bin/sync.nu
```

### What Gets Synced

From [`glittercowboy/taches-cc-resources`](https://github.com/glittercowboy/taches-cc-resources):

**Directories (skills):**
- `skills/create-agent-skills`
- `skills/create-slash-commands`
- `skills/create-subagents`

**Files (commands):**
- `commands/audit-skill.md`
- `commands/audit-slash-command.md`
- `commands/create-agent-skill.md`
- `commands/create-slash-command.md`
- `commands/create-subagent.md`
- `commands/heal-skill.md`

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
