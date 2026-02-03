---
description: Optimize a prompt for Claude Code skills and slash commands
argument-hint: <prompt text>
---

<objective>
Transform the provided prompt into a clear, structured format following Claude Code conventions.

Input prompt: $ARGUMENTS
</objective>

<process>
1. **Analyze the input prompt**
   - Identify the core objective and intended outcome
   - Detect vague language ("help with", "improve", "handle")
   - Note missing elements (success criteria, edge cases, output format)

2. **Apply XML structure**
   - `<objective>` - State what the task accomplishes and why
   - `<process>` - Number the execution steps
   - `<success_criteria>` - Define measurable completion criteria
   - Add `<edge_cases>` if boundary conditions exist

3. **Improve specificity**
   - Replace vague verbs with concrete actions
   - Add explicit output format when the task produces artifacts
   - Define decision criteria where choices exist
   - Use "Always...", "Never...", "If X, then Y" instead of "try to" or "should probably"

4. **Add edge case handling**
   - What happens with empty or invalid input?
   - What if the expected context is missing?
   - How should errors be handled?

5. **Keep it concise**
   - Only add structure that improves clarity
   - Avoid over-engineering simple prompts
   - Match complexity to the task
</process>

<output_format>
Present results in two sections:

## Optimized Prompt

```markdown
[The restructured prompt with XML tags]
```

## Changes Made

- **[Change]**: [Rationale based on prompting principle]
- **[Change]**: [Rationale based on prompting principle]
...
</output_format>

<principles>
Apply these prompting principles:

- **Be literal**: Claude does exactly what you ask, nothing more
- **Show, don't tell**: Examples communicate better than descriptions
- **Eliminate ambiguity**: Remove words like "try", "probably", "generally"
- **Define success**: Clear criteria prevent misalignment
- **Specify edge cases**: Don't leave Claude guessing
</principles>

<success_criteria>
- Output contains properly structured XML tags
- Vague language replaced with specific instructions
- Success criteria added if missing from original
- Edge cases addressed where relevant
- Changes explained with prompting rationale
- Result is concise, not over-engineered
</success_criteria>
