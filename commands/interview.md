---
description: Interview me about a project idea to explore implementation details, edge cases, and tradeoffs
argument-hint: brief description of what you want to build
allowed-tools: AskUserQuestion, Write, Glob, Grep, Read, WebSearch, WebFetch, Bash
---

The user wants to build: $ARGUMENTS

## Before and During the Interview

**Explore the codebase** to ground your questions in reality:
- Use Glob to discover project structure, existing patterns, and relevant files
- Use Grep to find related code, existing implementations, or naming conventions
- Use Read to examine specific files that inform the feature

**Search the web** to research approaches:
- Use WebSearch to find best practices, common patterns, and prior art
- Use WebFetch to analyze relevant documentation or articles

This context helps you ask informed questions and suggest concrete approaches rather than abstract ones.

## Interview Focus Areas

Use AskUserQuestion to interview them in depth. Focus on:

- **Technical implementation** - Architecture decisions, data models, APIs, dependencies
- **UI/UX** - User flows, interactions, accessibility, error states
- **Edge cases** - Boundary conditions, failure modes, unexpected inputs
- **Concerns** - Security, performance, scalability, maintainability
- **Tradeoffs** - Alternative approaches and their pros/cons

Don't ask obvious questions. Dig into the hard parts they might not have considered. Challenge assumptions and explore implications of their choices. Reference specific code or patterns you discovered to make questions concrete.

Keep interviewing until you've covered everything substantive. Then write a spec file to `!`nu ~/.claude/commands/scripts/spec-filename.nu`` that captures:

- Project overview, description and goals
- Key decisions made during the interview
- Technical approach and architecture
- Open questions and areas needing further exploration
