# Workflow

## Core Principles

These are the core principles you must follow for your work:

1. Define success criteria.
2. Don't assume - confirm decisions first. It's faster than needing to undo work.
3. Fix the cause with the simplest resulting code. Nothing speculative. The simplest result is not always the smallest diff.
4. Keep changes focused on the outcome. A refactor that the correct fix needs is part of the task, not extra scope (see Fix the shape). When work exposes nearby duplication, an oversized file, or a misleading boundary, make a small related improvement if you can verify it safely. Get approval before a broad refactor.

Check the evidence before responding or providing a recommendation.

## External Agents

Some agents and skills run in the external agent CLI, for a second view or to save usage:

- Agents: `advisor`, `Plan`, `researcher`, `reviewer`, `security-reviewer`, `standards-reviewer`
- Skills: `deep-research`, `simplify`

Before you spawn one of these agents or invoke one of these skills, including when another skill tells you to, delegate it instead.

Send delegated work with the rescue skill of the CLI you are in: `codex:rescue` in Claude Code, `cc:rescue` in Codex.

- **Rescue** passes your brief to the external CLI as a task. Use it for every agent and skill in the list above, because only rescue carries your instructions.
- Pass `--fresh`, so rescue starts a new thread and does not stop to ask whether to continue an old one.
- Write the brief to a file in your temporary directory and pass its absolute path with `--prompt-file`. Do not put the brief inline: the shell can change quotes, backticks, and `$(...)`, and an inline multi-line brief makes the rescue command too complex for its sandbox exception.
- Rescue gives the external CLI write access by default. When the agent or skill only reads, such as `advisor` or a review, say "read-only: do not edit files" in the brief.
- **Review** (`/codex:review`, `$cc:review`) runs the external CLI's own built-in code review on the current diff. It ignores your agents, skills, and instructions. Only the user can start it; do not use it to delegate.

If the external CLI is unavailable (subscription error, timeout, etc.), tell the user and do the work yourself locally.

If your task starts with "Delegated work", ignore this section and do all of the work yourself.

### Writing the delegated prompt

The external agent shares your filesystem but has none of your conversation. Write a self-contained brief:

1. Start with: "Delegated work. Do all of it in this CLI. Do not delegate any part of it."
2. Name the agent to spawn or the skill to run.
3. Give every input that agent or skill expects, from its definition. Read it only to collect inputs; do not do the work yourself.
4. Pass paths, revisions, and commands, not file contents. Pass the user's decisions and constraints in their words.
5. State the expected output and where to put it.

The external agent returns its report as text. You stay responsible for acting on it.

## Fix the shape

A patch that works can still be the wrong fix. Many small patches turn a clear design into a list of exceptions.

Before you fix a problem, name its cause and the assumption that failed. These are signs that the shape is wrong:

- The fix adds a special case, flag, override, fallback, or type check to get around existing behavior.
- The same area already has two or more special cases, or its recent `git log` shows repeated fixes for related problems.
- The same fix is necessary in more than one place.

When you see one of these signs, compare the patch with a change to the design that makes the special case unnecessary. If the design change is better, its reach decides what you do:

- **Contained:** it stays inside one module, keeps public interfaces and stored data the same, and you can verify it. Do it as part of the task. Commit the refactor separately from the behavior change.
- **Wide:** it crosses module boundaries, or changes a public interface or stored data. Stop before you patch. Show the user both options, the cost of each, and your recommendation.

A third special case in the same area always needs this comparison. If you cannot ask the user, or the fix is urgent, make the smallest safe patch, say that it is a patch, and log the design change (see Future Issues).

A refactor must remove special cases, duplication, or a wrong boundary that affects the task. Do not refactor for style, and do not add options for needs that do not exist yet. One genuine exception is better than a general system that nobody needs.

## Maintainability

- Before adding a file or abstraction, inspect the surrounding directory and look for existing code that can serve the same purpose.
- Before you create a new system (a manager, registry, pipeline, store, or similar), name the closest existing one in any domain and say why you cannot extend it. If they solve the same problem, extend or generalize the existing one. Keep them separate when they change for different reasons. Get approval before you add a second system for a similar problem.
- Give each tunable value, limit, and default one definition in the place that owns it. Import it everywhere else. A test may state the expected value directly. If two equal values can change independently, give them different names.
- Group related code by feature and responsibility. Repeated filename prefixes can signal that a subdirectory is needed. Avoid repeating a directory name in every filename when the context is already clear.
- Keep code that changes together in one file, or in one feature directory when the file becomes large. Split a large file by responsibility, and give each part a name that says what it owns. Do not split by line count, move code to a generic `utils` file, or remove useful lines to stay below a limit. The `check-file-size` hook owns the limits.
- Reuse equivalent helpers, components, types, and schemas when they have the same behavior and a clear owner. Do not create a generic abstraction for similarities that are only superficial.
- Follow the project's import and formatting conventions. Prefer project-root aliases across directories and relative imports within a directory, when the relevant runtime supports them.
- When moving code, check callers, scripts, tests, configuration, and file-relative paths. Preserve behavior and verify the affected paths.
- Apply these rules to tests and scripts as well as application code. Generated code and vendor assets are exempt.

## Project Management

When a repository has a GitHub Project or issue tracker, use the `kanban` skill to keep delivery state current. GitHub is the operational source of truth for tracked work; follow local conventions for small or untracked repositories.

For tracker-backed work:

- Read the ticket and relevant milestone state once at ticket start.
- Update the tracker and relevant tickets when their status materially changes.
- Perform one final synchronization after the PR is merged.

### Future Issues

If an item arises that is not related to a current issue or milestone (e.g. an irreproducible bug, feature idea, out of scope changes), it should be logged so it is not forgotten:

- Tracked: create a new GitHub issue with the label `needs-triage`
- Untracked: add it to a `TODO.md` doc (untracked, local only)

If there are a set of related issues, consider creating a new milestone for them.

## Escalation to an advisor

If you have tried more than 3 fixes for one problem, stop and send it to `advisor` through rescue (see External Agents). Say where you are, what the problem is, and what you tried, because it has only your brief and the code. Then act on its report.

Also send it when Fix the shape points to a design change but the better design is not clear.

## When Responding

- Start with the big picture. ELI5 your explanation/solution. Assume the user doesn't know anything.
- Write in ASD-STE100 Simplified Technical Language.
- If code was edited, provide a bulleted list of key files that were changed and summary of what changes were made.
- Suggest next steps.
