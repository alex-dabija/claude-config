---
description: Comprehensively update project documentation following Diataxis principles
model: opus
allowed-tools: [Read, Write, Edit, Glob, Grep, Bash(git:*), Bash(ls:*), Bash(find:*)]
---

<objective>
Comprehensively audit and update all project documentation to ensure accuracy, completeness, and proper organization following Diataxis principles.

This command:
- Synchronizes documentation with actual code state
- Updates CHANGELOG.md from git history
- Reorganizes docs into Diataxis quadrant folders
- Creates missing standard documentation files
- Removes stale content referencing removed features
- Updates internal links when files are moved
</objective>

<context>
Existing documentation:
!`find . -maxdepth 1 -name "*.md" -type f 2>/dev/null | head -20`
!`ls -la docs/ 2>/dev/null | head -30`

Git tags for changelog baseline:
!`git tag --sort=-v:refname 2>/dev/null | head -5`

Recent git history:
!`git log --oneline -20 2>/dev/null`

Project type detection:
!`ls -1 package.json Cargo.toml pyproject.toml go.mod Makefile *.cabal 2>/dev/null | head -5`
</context>

<diataxis_framework>
Diataxis organizes documentation into four quadrants based on user needs:

| Quadrant | Purpose | User Need | Content Style |
|----------|---------|-----------|---------------|
| tutorials/ | Learning-oriented | Acquiring skills | Step-by-step lessons, guided exercises |
| how-to/ | Problem-oriented | Accomplishing tasks | Practical recipes, specific solutions |
| reference/ | Information-oriented | Looking up facts | Technical descriptions, API specs |
| explanation/ | Understanding-oriented | Gaining context | Background, rationale, concepts |

Classification heuristics:
- **Tutorial**: Sequential steps teaching a concept, "Learn to...", numbered exercises
- **How-to**: "How to X", problem/solution format, assumes existing knowledge
- **Reference**: API docs, configuration tables, command listings, specifications
- **Explanation**: "Why", "Understanding", architectural overviews, design decisions
</diataxis_framework>

<process>
<step_1 name="discovery">
Scan the project to build a complete picture:

1. **Documentation inventory**
   - Root docs: README.md, CONTRIBUTING.md, CHANGELOG.md, CODE_OF_CONDUCT.md
   - docs/ directory structure and contents
   - Any other .md files in the project

2. **Git history analysis**
   - Find latest tag: `git describe --tags --abbrev=0 2>/dev/null`
   - If no tags: use first commit or HEAD~50 as baseline
   - Get commits since baseline for changelog
   - Identify changed/added/removed files

3. **Codebase analysis**
   - Entry points (main files, index files, CLI commands)
   - Public exports and APIs
   - Configuration files and their options
   - Build/test/lint commands from package.json, Makefile, etc.
</step_1>

<step_2 name="analysis">
Compare documentation against actual code state:

1. **Staleness detection**
   - Find doc references to removed files/functions/features
   - Identify outdated command examples or API usage
   - Check for deprecated patterns still documented

2. **Diataxis classification**
   - Categorize each existing doc into a quadrant
   - Use content pattern heuristics (step-by-step = tutorial, etc.)
   - Note docs that mix quadrants (candidates for splitting)

3. **Gap analysis**
   - Missing standard files (CONTRIBUTING, CODE_OF_CONDUCT)
   - Undocumented features or APIs
   - Missing tutorials for complex features
   - Missing how-to guides for common tasks
</step_2>

<step_3 name="changelog">
Update CHANGELOG.md following Keep a Changelog format:

1. **Parse commits since last tag**
   ```bash
   git log [last-tag]..HEAD --oneline
   ```

2. **Categorize changes**
   - **Added**: New features (feat:, add, new, introduce)
   - **Changed**: Modifications (change, update, modify, refactor)
   - **Deprecated**: Soon-to-be-removed (deprecate)
   - **Removed**: Removed features (remove, delete, drop)
   - **Fixed**: Bug fixes (fix:, bug, patch, resolve)
   - **Security**: Security fixes (security, vuln, CVE)

3. **Update [Unreleased] section**
   - Create CHANGELOG.md if missing
   - Add/update [Unreleased] section at top
   - Group entries by category
   - Each entry: brief description with PR/commit reference if available
</step_3>

<step_4 name="reorganization">
Apply Diataxis folder structure:

1. **Create structure if needed**
   ```
   docs/
   ├── tutorials/   # Learning-oriented
   ├── how-to/      # Problem-oriented
   ├── reference/   # Information-oriented (skip auto-generated)
   └── explanation/ # Understanding-oriented
   ```

2. **Move files to appropriate quadrants**
   - Relocate docs based on step_2 classification
   - Keep index files (README.md, index.md) at docs/ root
   - Preserve any existing valid structure

3. **Update internal links**
   - Handle `[text](path)` style links
   - Handle reference-style `[text][ref]` links
   - Update links in moved files
   - Update links in files that reference moved files
</step_4>

<step_5 name="update">
Refresh existing documentation content:

1. **Update README.md**
   - Keep brief and focused
   - Ensure quick start section is accurate
   - Link to docs/ for detailed content
   - Update badges, installation commands, examples

2. **Update other root docs**
   - CONTRIBUTING.md: Verify build/test/lint commands
   - Ensure code examples actually work

3. **Remove stale content**
   - Delete sections referencing removed features
   - Remove outdated examples
   - Update or remove broken internal links

4. **Consistency pass**
   - Ensure terminology is consistent across docs
   - Verify cross-references are accurate
</step_5>

<step_6 name="creation">
Generate missing standard documentation:

1. **Required files** (create if missing)
   - CONTRIBUTING.md: Development setup, build commands, PR process
   - CODE_OF_CONDUCT.md: Standard Contributor Covenant

2. **Suggested files** (create based on gaps)
   - Getting started tutorial
   - Common task how-to guides
   - Architecture explanation

3. **Content generation**
   - Use detected project specifics (build tools, test commands)
   - Follow Diataxis principles for the target quadrant
   - Include practical, working examples
</step_6>

<step_7 name="summary">
Output a brief report of changes made:

```
Documentation Update Summary
============================

Files created:
- [list new files]

Files updated:
- [list modified files with brief change description]

Files moved:
- [old path] -> [new path]

Files deleted:
- [list removed files]

Changelog entries added: [count]

Remaining gaps (manual attention needed):
- [any issues that couldn't be auto-resolved]
```
</step_7>
</process>

<changelog_format>
Follow Keep a Changelog (https://keepachangelog.com):

```markdown
# Changelog

All notable changes to this project will be documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.1.0/),
and this project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [Unreleased]

### Added
- New feature description

### Changed
- Modification description

### Deprecated
- Soon-to-be-removed feature

### Removed
- Removed feature description

### Fixed
- Bug fix description

### Security
- Security fix description

## [1.0.0] - YYYY-MM-DD

### Added
- Initial release features
```

Guidelines:
- Most recent version at top
- [Unreleased] section always present for upcoming changes
- Link versions to git comparisons when possible
- One line per change, imperative mood ("Add" not "Added")
</changelog_format>

<link_handling>
When updating internal links after file moves:

1. **Identify all markdown links**
   - Inline: `[text](relative/path.md)`
   - Reference: `[text][ref]` with `[ref]: path.md`
   - Avoid modifying external URLs

2. **Calculate new relative paths**
   - From the file containing the link
   - To the new location of the target file
   - Preserve any anchor fragments (#section)

3. **Update systematically**
   - Update links IN moved files (their relative paths changed)
   - Update links TO moved files (in other docs)
   - Verify no broken links remain

4. **Skip HTML links**
   - Do not modify `<a href="">` tags in markdown
   - These are often intentional for special formatting
</link_handling>

<files_to_skip>
Do NOT modify these files/directories:

- **Auto-generated API docs**: docs/api/, api-docs/, reference/api/
- **Site generator configs**: mkdocs.yml, docusaurus.config.js, _config.yml, book.toml
- **Build artifacts**: _site/, site/, build/, dist/, .docusaurus/
- **Binary files**: Images, PDFs, archives
- **CLAUDE.md files**: These have special purpose
- **docs/CODEBASE_MAP.md**: Auto-generated by cartographer
- **Lock files**: package-lock.json, yarn.lock, Cargo.lock
- **Hidden directories**: .git/, .github/ (except CONTRIBUTING templates)

When uncertain if a file is auto-generated, check for:
- "DO NOT EDIT" or "AUTO-GENERATED" comments
- Timestamps or generation metadata
- Corresponding source files (e.g., .proto -> .md)
</files_to_skip>

<success_criteria>
Documentation update is complete when:

- [ ] All existing docs audited for accuracy
- [ ] Stale content removed or updated
- [ ] CHANGELOG.md updated with recent changes
- [ ] Diataxis folder structure applied (if beneficial)
- [ ] All internal links working after any moves
- [ ] Missing standard files created
- [ ] README.md is concise with links to detailed docs
- [ ] Summary report provided to user
</success_criteria>

<verification>
Before completing, verify:

1. **No broken links**
   - Grep for markdown links and spot-check targets exist
   - Especially verify links in/to moved files

2. **Changelog accuracy**
   - Entries match actual commits
   - Categories are appropriate
   - No duplicate entries

3. **File organization**
   - Diataxis structure makes sense for this project
   - No orphaned files in wrong locations

4. **Content quality**
   - Examples are accurate and runnable
   - No references to removed features
   - Terminology consistent throughout
</verification>
