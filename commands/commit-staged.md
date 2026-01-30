---
description: Commit staged changes using Conventional Commits format
argument-hint: optional context or hints for the commit message
allowed-tools: Bash(git diff *), Bash(git log *), Bash(git commit *), Bash(git status *)
model: sonnet
---

Commit the currently staged changes using Conventional Commits format.

If the user provided arguments (`$ARGUMENTS`), use them as context or hints when composing the commit message. They may describe the intent, scope, or type of change. Do not use them verbatim — incorporate them naturally into a well-formed Conventional Commits message.

## Steps

1. Run `git status`, `git diff --cached`, and `git diff --cached --stat` to inspect what is staged.
2. Run `git log --oneline -10` to see recent commit message style in this repo.
3. If there are no staged changes, inform the user and stop.
4. Compose a commit message following the Conventional Commits specification:
   - Allowed types: `feat`, `fix`, `docs`, `style`, `refactor`, `perf`, `test`, `build`, `ci`, `chore`, `revert`
   - Format: `type(scope): description` — scope is optional but prefer it if recent commits use scopes
   - For breaking changes, add an exclamation mark after the type/scope (e.g. `feat!: ...`), and optionally a `BREAKING CHANGE:` footer
   - Infer the scope from the area of the codebase being changed and the conventions in recent commits
   - Keep the first line under 72 characters
   - Match the style and tone of recent commits in this repo
   - For non-trivial changes, add a blank line after the subject followed by a brief body explaining *why* the change was made
5. Create the commit using `git commit` with the composed message passed via HEREDOC. Never use `--no-verify`, `--no-gpg-sign`, or `--amend`.
6. If the commit fails due to a pre-commit hook, inform the user with the error output and stop. Do not retry or work around hook failures.
7. Run `git status` to confirm the commit succeeded.
8. Run `git log --oneline -1` to display the resulting commit hash and message.
