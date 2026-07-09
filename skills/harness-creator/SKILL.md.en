---
name: harness-creator
description: >-
  Build, audit, and improve lightweight harnesses for AI coding agents: AGENTS.md/CLAUDE.md,
  feature state, verification workflows, scope boundaries, lifecycle handoff,
  memory persistence, context control, tool safety, and multi-agent coordination.
license: MIT
---

# Harness Creator

Use this skill to make a repository easier for coding agents to start, stay in scope, verify work, and resume across sessions. Keep the harness small enough that agents actually follow it.

Not for model selection, prompt tuning in isolation, chat UI design, or general app architecture.

## Core Model

Every useful coding-agent harness has five subsystems:

| Subsystem | Minimal artifact | Purpose |
|---|---|---|
| Instructions | `AGENTS.md` or `CLAUDE.md` | Startup path, working rules, definition of done |
| State | `feature_list.json`, `progress.md` | Current feature, status, evidence, next step |
| Verification | `init.sh` or documented commands | Tests/checks the agent must run before claiming done |
| Scope | Feature dependencies and done criteria | Prevents overreach and half-finished work |
| Lifecycle | `session-handoff.md`, end-of-session routine | Makes the next session restartable |

## First Move

1. Inspect what already exists: instruction files, feature/state files, verification commands, docs, package manifests.
2. Check the target's *shape*. If it's a parent folder whose children are each their own service repo (multiple siblings, each with its own `.git`/manifest, often its own `AGENTS.md`), you're harnessing an **umbrella**, not a repo — the deliverable is a workspace map + a boundary contract map, not the five per-repo files. Read [Multi-Service (Umbrella)](references/multi-service-pattern.md) before scaffolding.
3. **Offer the applicable choices — don't decide the optional layers silently.** Infer what's safe (stack, package manager, verification commands, file name). But where an *optional layer* plausibly applies and the choice changes the harness, present it and let the user pick instead of scaffolding uninvited or skipping unmentioned — e.g. `AGENTS.md` vs `CLAUDE.md`; whether a UI project gets a `DESIGN.md` and its engine (Stitch-generated, Figma-sourced, or hand-written); which curated skills/suite to bless in a `## Toolkit`; whether to add restraint (`ponytail`), memory, or multi-agent coordination. Ask the decision points, not things you can read from the repo.
4. **On an existing harness, ask before re-choosing.** If the target already has an instruction file, state files, a `DESIGN.md`, or a `## Toolkit`, report what's there and ask — per choice — whether to keep it or revisit it (e.g. "DESIGN.md is Stitch-based — keep it, switch to Figma, or leave as-is?"). Never silently overwrite or silently skip; run `improve-harness.mjs` to surface structural gaps, and remember overwrites always need explicit approval.
5. Prefer a minimal harness first. Add memory, tool safety, multi-agent, design-system, multi-service, toolchain, or benchmark details only when the user's problem calls for them.

## Common Tasks

### Create a harness

Use the bundled script when working on a local repository:

```bash
node skills/harness-creator/scripts/create-harness.mjs --target /path/to/project
```

Options:

- `--agent-file CLAUDE.md` for Claude-oriented projects.
- `--package-manager npm|pnpm|yarn|bun` when detection is wrong.
- `--commands "cmd one,cmd two"` for custom verification.
- `--design` for UI projects: also scaffolds `DESIGN.md` (google-labs-code/design.md format), a Design section in the instruction file, and a commented lint hook in `init.sh`. When any frontend project is detected (React/Vue/Svelte/Angular/Astro, Tailwind, static HTML+CSS, React Native/Flutter, …) without `--design`, the script suggests it — and Google Stitch as the generator — instead of scaffolding uninvited. If the Stitch MCP is not already configured (checked in `./.mcp.json` and `~/.claude.json`), the suggestion includes the `claude mcp add stitch …` command; if it is, it skips the command and just points the agent at the tools. See [Design System](references/design-system-pattern.md).
- `--force` only after confirming overwrites are acceptable.

Decide the flags *with* the user, not for them: confirm the instruction-file name and which optional layers apply (`--design` and its engine, toolkit, restraint) before running — and if a harness already exists, ask what to keep vs. revisit (see [First Move](#first-move)) rather than re-running blindly.

Then explain what was created and how the user should replace placeholder feature entries.

For a **multi-service umbrella** (a parent folder of several service repos), don't run this script at the parent — it scaffolds per-repo files (`feature_list.json`, `init.sh`) that belong *inside* each service. Hand-author the workspace `CLAUDE.md` (system map + routing) and `CONTRACTS.md` (boundary map) per [Multi-Service (Umbrella)](references/multi-service-pattern.md), and run the script only inside each service that still lacks a harness.

### Audit an existing harness

Run:

```bash
node skills/harness-creator/scripts/validate-harness.mjs --target /path/to/project
```

Report the five subsystem scores, the lowest-scoring area, and the first 2-3 changes that would improve reliability. Treat the lowest score as a candidate bottleneck; confirm with failures, logs, or task outcomes before claiming causality.

The rubric assumes a feature-development repo. When the target has no project manifest and no feature tracker (a workspace, docs, or meta-repo), the script prints a caveat — read low state/lifecycle scores there as "not applicable", not as defects, and do not scaffold files the repo doesn't need to chase the number.

### Improve an existing harness

When a harness exists but scores below target, run:

```bash
node skills/harness-creator/scripts/improve-harness.mjs --target /path/to/project
```

It prints a concrete remediation for every failed check, lowest subsystem first. Text-level gaps (missing sections, rules) are hand edits you make from those remediations. To fill *structural* gaps mechanically, add `--apply`: it scaffolds only the standard files that are missing and never overwrites an existing one (existing files are reported "skipped"). Re-score with `validate-harness.mjs` afterward, and remember a structural fix is not a behavioral guarantee — confirm with a real agent session.

### Produce a report

Use when the user wants a shareable assessment:

```bash
node skills/harness-creator/scripts/render-assessment-html.mjs --target /path/to/project
node skills/harness-creator/scripts/run-benchmark.mjs --target /path/to/project --html /path/to/report.html
```

Be clear that this is a structural benchmark. Real effectiveness still needs before/after agent sessions on representative tasks.

## When to Read References

Load only the reference needed for the user's problem. The references serve two audiences — know which one you're in:

**Harnessing a repo** — the default. Artifacts an agent reads and writes in a project (`AGENTS.md`, state files, design, restraint):

- Umbrella of several service repos (seams, contract map): [Multi-Service (Umbrella)](references/multi-service-pattern.md)
- Design source of truth for UI/frontend work: [Design System](references/design-system-pattern.md)
- Which skills/tools the agent should reach for (recommended capabilities): [Toolchain](references/toolchain-pattern.md)
- Restraint / anti-over-engineering: [Minimalism & Restraint](references/minimalism-restraint-pattern.md)
- Reusable workflows packaged as skills: [Skill Runtime](references/skill-runtime-pattern.md)
- Non-obvious failure modes: [Gotchas](references/gotchas.md)

**Building an agent runtime** — advanced. Mechanisms *inside* the agent (memory stores, tool gating, context budget, orchestration). Read these for the design principle; skip the runtime-implementation detail if you only need a repo harness:

- Memory across sessions: [Memory Persistence](references/memory-persistence-pattern.md)
- Context budget and progressive disclosure: [Context Engineering](references/context-engineering-pattern.md)
- Permissions, tools, concurrency: [Tool Registry & Safety](references/tool-registry-pattern.md)
- Delegation and parallel agents: [Multi-Agent Coordination](references/multi-agent-pattern.md)
- Hooks, startup, long-running work: [Lifecycle & Bootstrap](references/lifecycle-bootstrap-pattern.md)

## Design Rules

- Keep the root instruction file short: routing and invariants, not a full manual.
- Treat the optional layers (design + its engine, toolkit, restraint, memory, multi-agent, multi-service) as **choices to offer, not defaults to impose**: on a fresh repo, present the applicable ones and let the user pick the engine/suite; on an existing harness, surface what's already there and ask whether to keep or revisit each. Never silently overwrite or silently skip.
- Put project facts in project docs, not in the skill.
- Make verification commands explicit and runnable.
- Require evidence before marking a feature done.
- Use one active feature unless the harness has explicit multi-agent ownership boundaries.
- Prefer append/update state files over relying on chat history.
- Separate rules from state by *lifetime*: durable conventions (external-tool usage, delegation/review policy) belong in the instruction file; ephemeral state (current feature, progress) in state files. When a feature closes, promote the long-lived rules it produced out of the feature notes. See [Gotchas](references/gotchas.md) #18.
- For external async operations (generation, remote builds, cloud jobs), bake in: record fire timestamps, poll patiently, treat client timeout as "still running" not "failed", and never re-fire before the service's known latency elapses. See [Gotchas](references/gotchas.md) #16.
- Govern restraint, not just scope: bake a short minimalism clause (YAGNI → reuse → stdlib → native → one line) into the instruction file so agents don't over-build *inside* an in-scope feature. See [Minimalism & Restraint](references/minimalism-restraint-pattern.md); for always-on enforcement, point the user at the `ponytail-resolve` skill.
- For UI/frontend projects, give agents a persistent design source of truth: add a `DESIGN.md` (google-labs-code/design.md format) at the repo root and point the instruction file at it. Skip it for backend/CLI/library work. When the design must be *generated* (greenfield/redesign), recommend Google Stitch and its first-party MCP + `stitch-skills` suite, which emit that same `DESIGN.md`. See [Design System](references/design-system-pattern.md).
- For a multi-service umbrella (a parent folder of several service repos), harness the *seams*, not the parent: a workspace instruction file that maps and routes to each service's own harness, plus a `CONTRACTS.md` that is the single source of truth per boundary — point to machine-readable schemas where they exist, hand-write only the queue/event layer that has none. Don't scaffold workspace-level `feature_list.json`/`init.sh`. See [Multi-Service (Umbrella)](references/multi-service-pattern.md).
- Surface the capabilities an agent should reach for as a short `## Toolkit` section (≤ 3–6 skills/tools, by project shape) — point, don't inline: name each, when to use it, how to get it. Keep on-demand skills (`diagnose`, `tdd`, `caveman`) in the list, always-on behavior (`ponytail`) in hooks, and UI review skills in the Definition of Done. Delegate the long tail to `find-skills`. See [Toolchain](references/toolchain-pattern.md).
- Never hide destructive behavior in scripts; overwrites require explicit user approval.

## Deliverable Checklist

For a usable minimal harness, leave the target project with:

- [ ] `AGENTS.md` or `CLAUDE.md`
- [ ] `feature_list.json`
- [ ] `progress.md`
- [ ] `init.sh`
- [ ] Optional `session-handoff.md` for multi-session work
- [ ] Optional `DESIGN.md` (with an instruction-file pointer) for UI/frontend projects
- [ ] Optional `## Toolkit` section (≤ 3–6 recommended skills/tools by project shape) — see [Toolchain](references/toolchain-pattern.md)
- [ ] Documented verification evidence or next action

For a **multi-service umbrella** the deliverable is different: a workspace `CLAUDE.md` (system map + routing) and a `CONTRACTS.md` (boundary map) at the parent, *instead of* the five per-repo files — those live inside each service. See [Multi-Service (Umbrella)](references/multi-service-pattern.md).

If you cannot create files, provide exact file contents and commands instead.
