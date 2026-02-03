---
description: Comprehensively update project documentation following Diataxis principles
model: opus
allowed-tools: [Read, Write, Edit, Glob, Grep, Bash(git:*), Bash(ls:*), Bash(find:*)]
---

<objective>
Comprehensively audit and update all project documentation to ensure accuracy, completeness, and proper organization following Diataxis principles.

This command:
- Synchronizes documentation with actual code state
- Reorganizes docs into Diataxis quadrant folders
- Removes stale content referencing removed features
- Updates internal links when files are moved
</objective>

<context>
Existing documentation:
!`find . -maxdepth 1 -name "*.md" -type f 2>/dev/null | head -20`
!`ls -la docs/ 2>/dev/null | head -30`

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
   - Root docs: README.md
   - docs/ directory structure and contents
   - Any other .md files in the project

2. **Codebase analysis**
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
   - Undocumented features or APIs
   - Missing tutorials for complex features
   - Missing how-to guides for common tasks
</step_2>

<step_3 name="reorganization">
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
</step_3>

<step_4 name="update">
Refresh existing documentation content:

1. **Update README.md**
   - Keep brief and focused
   - Ensure quick start section is accurate
   - Link to docs/ for detailed content
   - Update badges, installation commands, examples

2. **Remove stale content**
   - Delete sections referencing removed features
   - Remove outdated examples
   - Update or remove broken internal links

3. **Consistency pass**
   - Ensure terminology is consistent across docs
   - Verify cross-references are accurate
</step_4>

<step_5 name="summary">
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

Remaining gaps (manual attention needed):
- [any issues that couldn't be auto-resolved]
```
</step_5>
</process>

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
- **Hidden directories**: .git/, .github/

When uncertain if a file is auto-generated, check for:
- "DO NOT EDIT" or "AUTO-GENERATED" comments
- Timestamps or generation metadata
- Corresponding source files (e.g., .proto -> .md)
</files_to_skip>

<success_criteria>
Documentation update is complete when:

- [ ] All existing docs audited for accuracy
- [ ] Stale content removed or updated
- [ ] Diataxis folder structure applied (if beneficial)
- [ ] All internal links working after any moves
- [ ] README.md is concise with links to detailed docs
- [ ] Summary report provided to user
</success_criteria>

<verification>
Before completing, verify:

1. **No broken links**
   - Grep for markdown links and spot-check targets exist
   - Especially verify links in/to moved files

2. **File organization**
   - Diataxis structure makes sense for this project
   - No orphaned files in wrong locations

3. **Content quality**
   - Examples are accurate and runnable
   - No references to removed features
   - Terminology consistent throughout
</verification>
