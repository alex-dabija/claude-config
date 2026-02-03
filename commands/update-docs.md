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
- Generates architecture documentation with Mermaid diagrams
- Extracts and reorganizes architecture content from CLAUDE.md/README
- Removes stale content referencing removed features
- Updates internal links when files are moved
</objective>

<context>
Existing documentation:
!`find . -maxdepth 1 -name "*.md" -type f 2>/dev/null | head -20`
!`ls -la docs/ 2>/dev/null | head -30`

Project type detection:
!`ls -1 package.json Cargo.toml pyproject.toml go.mod Makefile *.cabal 2>/dev/null | head -5`

Architecture indicators:
!`ls -1 flake.nix docker-compose.yml docker-compose.yaml k8s/ kubernetes/ 2>/dev/null | head -5`
!`ls -d */ 2>/dev/null | head -15`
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

<step_2b name="architecture_analysis">
Analyze and document the project's architecture:

1. **Pattern detection**
   - Identify build system (Nix flake, Make, npm scripts, Cargo workspace, etc.)
   - Detect project structure (monorepo, microservices, modular monolith, plugin architecture)
   - Recognize framework conventions (Rails, Django, Next.js, Express, etc.)
   - See `<architecture_patterns>` for detection heuristics

2. **Architecture extraction**
   - Find existing architecture docs in CLAUDE.md, README.md, and other files
   - Identify content to extract: system overviews, component descriptions, data flows
   - Note inline rationale and design decisions worth preserving
   - Plan extraction without breaking source file coherence

3. **Architecture documentation**
   Create focused documents based on project complexity:

   ```
   docs/
   ├── explanation/
   │   └── architecture-overview.md    # High-level design, rationale, concepts
   └── reference/
       ├── directory-structure.md      # Folder organization with purposes
       ├── component-relationships.md  # Module/service interactions
       └── data-flow.md               # How data moves through the system
   ```

   - Use Mermaid diagrams for visual representation (see `<mermaid_guidelines>`)
   - Include inline rationale explaining "why" alongside "what"
   - Link to CODEBASE_MAP.md if it exists (complements, doesn't duplicate)
   - Scale depth to project complexity (simple projects may only need overview)

4. **Content placement**
   - Conceptual content (why, rationale, concepts) → `docs/explanation/`
   - Factual content (specs, structure, APIs) → `docs/reference/`
   - When content is mixed, prefer explanation/ and link to reference/
</step_2b>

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

Architecture documentation:
- [list architecture docs created]
- Patterns detected: [build system, project structure, framework]

Files created:
- [list new files]

Files updated:
- [list modified files with brief change description]

Files moved:
- [old path] -> [new path]

Content extracted:
- [source file] -> [destination file] (what was extracted)

Files deleted:
- [list removed files]

Remaining gaps (manual attention needed):
- [any issues that couldn't be auto-resolved]
```
</step_5>
</process>

<architecture_patterns>
Detect architectural patterns by checking for indicator files:

## Build Systems

| Pattern | Indicators | Documentation Focus |
|---------|------------|---------------------|
| Nix Flake | `flake.nix`, `nix/` directory | Flake inputs, outputs, module structure |
| Make | `Makefile`, `GNUmakefile` | Target descriptions, dependency graph |
| npm/Node | `package.json` with scripts | Script purposes, dev vs prod commands |
| Cargo Workspace | `Cargo.toml` with `[workspace]` | Crate relationships, feature flags |
| Go Modules | `go.mod`, `go.work` | Module boundaries, internal packages |
| Python | `pyproject.toml`, `setup.py` | Package structure, entry points |

## Project Structures

| Pattern | Indicators | Documentation Focus |
|---------|------------|---------------------|
| Monorepo | `packages/`, `apps/`, `libs/`, workspace config | Package purposes, shared dependencies |
| Microservices | `docker-compose.yml`, `k8s/`, multiple Dockerfiles | Service boundaries, communication patterns |
| Modular Monolith | Internal module directories with clear boundaries | Module responsibilities, allowed dependencies |
| Plugin Architecture | `plugins/`, `extensions/`, plugin config | Extension points, plugin API |

## Framework Conventions

| Framework | Indicators | Documentation Focus |
|-----------|------------|---------------------|
| Rails | `app/`, `config/routes.rb`, `db/migrate/` | MVC structure, routing, migrations |
| Django | `settings.py`, `urls.py`, app directories | App purposes, URL patterns, models |
| Next.js | `pages/` or `app/`, `next.config.js` | Routing strategy, API routes, rendering |
| Express/Fastify | Route files, middleware directories | Middleware stack, route organization |
| React | `src/components/`, `src/hooks/` | Component hierarchy, state management |
| CLI Tool | `bin/`, `commands/`, argument parsing | Command structure, subcommands |

When multiple patterns are detected, document each layer appropriately.
</architecture_patterns>

<architecture_docs>
Templates for architecture documentation files:

## docs/explanation/architecture-overview.md

```markdown
# Architecture Overview

Brief description of what this system does and its primary design goals.

## Design Principles

- Principle 1: [rationale]
- Principle 2: [rationale]

## System Context

```mermaid
flowchart LR
    User --> System
    System --> ExternalService
    System --> Database
```

High-level description of how the system fits into its environment.

## Key Components

Overview of major components and their responsibilities.

## Technology Choices

| Choice | Rationale |
|--------|-----------|
| [Technology] | [Why it was chosen] |
```

## docs/reference/directory-structure.md

```markdown
# Directory Structure

```mermaid
flowchart TD
    Root["/"] --> src
    Root --> docs
    Root --> tests
    src --> components
    src --> utils
```

| Directory | Purpose |
|-----------|---------|
| `src/` | Application source code |
| `src/components/` | Reusable UI components |
| `docs/` | Project documentation |
| `tests/` | Test suites |
```

## docs/reference/component-relationships.md

```markdown
# Component Relationships

## Dependency Graph

```mermaid
flowchart TD
    A[Component A] --> B[Component B]
    A --> C[Component C]
    B --> D[Shared Utility]
    C --> D
```

## Component Descriptions

### Component A
- **Purpose**: [description]
- **Dependencies**: B, C
- **Dependents**: [who uses this]

### Component B
- **Purpose**: [description]
- **Dependencies**: D
- **Dependents**: A
```

## docs/reference/data-flow.md

```markdown
# Data Flow

## Request Lifecycle

```mermaid
sequenceDiagram
    participant User
    participant API
    participant Service
    participant Database

    User->>API: Request
    API->>Service: Process
    Service->>Database: Query
    Database-->>Service: Results
    Service-->>API: Response
    API-->>User: Response
```

## Data Transformations

Description of how data is transformed as it moves through the system.
```
</architecture_docs>

<mermaid_guidelines>
Best practices for generating Mermaid diagrams:

## Diagram Types

| Use Case | Diagram Type | Syntax |
|----------|--------------|--------|
| Component relationships | flowchart | `flowchart TD` or `flowchart LR` |
| Request/response flows | sequence | `sequenceDiagram` |
| State machines | state | `stateDiagram-v2` |
| Class relationships | class | `classDiagram` |
| Entity relationships | er | `erDiagram` |

## Flowchart Direction

- `TD` (top-down): Best for hierarchies, directory structures
- `LR` (left-right): Best for pipelines, data flows
- `BT` (bottom-up): Rarely needed
- `RL` (right-left): Rarely needed

## Naming Conventions

```mermaid
flowchart LR
    %% Use descriptive IDs
    UserInput[User Input] --> Validator
    Validator --> |valid| Processor
    Validator --> |invalid| ErrorHandler[Error Handler]
```

- Use PascalCase or descriptive IDs for nodes
- Add labels in brackets for display names with spaces
- Use edge labels for relationship descriptions

## Complexity Guidelines

- **Keep diagrams focused**: One concept per diagram
- **Limit nodes**: 7-10 nodes maximum per diagram
- **Split large diagrams**: Create multiple focused diagrams rather than one complex one
- **Use subgraphs** for grouping related components:

```mermaid
flowchart TD
    subgraph Frontend
        UI[User Interface]
        State[State Manager]
    end
    subgraph Backend
        API
        DB[(Database)]
    end
    UI --> API
    State --> UI
    API --> DB
```

## Style Notes

- Prefer explicit relationships over implicit grouping
- Include a brief text description alongside each diagram
- Diagrams complement prose; don't replace explanations entirely
</mermaid_guidelines>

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
- **docs/CODEBASE_MAP.md**: Auto-generated by cartographer
- **Lock files**: package-lock.json, yarn.lock, Cargo.lock
- **Hidden directories**: .git/, .github/

**Special handling for CLAUDE.md**:
- Do NOT delete or fundamentally restructure CLAUDE.md files
- DO extract architecture content (system overviews, component descriptions) into proper docs/
- Leave CLAUDE.md with its core purpose: quick reference for AI assistants
- Add links from CLAUDE.md to the new architecture docs where content was extracted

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
- [ ] Architecture documentation created (scaled to project complexity)
- [ ] Architecture content extracted from CLAUDE.md/README where appropriate
- [ ] Mermaid diagrams included for visual architecture representation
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

4. **Architecture documentation**
   - Diagrams accurately reflect current codebase structure
   - Mermaid syntax is valid (proper node IDs, edge labels, directions)
   - Architecture docs complement CODEBASE_MAP.md (if it exists) without duplicating
   - Inline rationale explains "why" not just "what"

5. **Extraction verification**
   - Content extracted from CLAUDE.md/README is properly relocated
   - Source files have links to new locations
   - No orphaned or duplicated architecture content
</verification>
