# Toolchain Pattern (Recommended Capabilities)

The five core subsystems tell an agent *how this repo works*. They don't tell it *which capabilities to reach for* — so an agent hand-rolls a debugging loop instead of invoking `diagnose`, burns context instead of `caveman`, or ships UI with no review pass because nothing pointed it at a guidelines skill. The best skills and tools are worthless to an agent that doesn't know they exist.

harness-creator already recommends capabilities *ad hoc* — Google Stitch for design generation, `ponytail-resolve` for always-on restraint. This pattern makes that a **systematic layer**: a short, curated list of the capabilities an agent should reach for in *this* project, how to get each if missing, and when to use it — without turning the instruction file into a catalog.

## The one rule: point, don't inline

The founding constraint of a harness is *"small enough that agents actually follow it."* A `## Toolkit` section that inlines each skill's usage becomes a manual nobody reads. So this layer obeys the same discipline as `DESIGN.md` and `CONTRACTS.md`: **name the capability, one line on when to use it, one line on how to get it — and let the skill's own progressive disclosure carry the detail.** The harness routes to a capability; it never restates it.

## Sort by kind first — they're handled differently

Authors conflate four kinds of "tool." Each folds into the harness a different way:

| Kind | Examples | How the harness handles it |
|---|---|---|
| **On-demand skill** | `diagnose`, `tdd`, `verify`, `caveman` | Name + trigger + install line; the agent invokes it when the situation matches |
| **Always-on hook** | `ponytail` (minimalism) | Wired into `settings.json` hooks — runs every turn, never "invoked". Point at its installer (`ponytail-resolve`), don't list it as a skill to call |
| **Review-guideline skill** | `web-design-guidelines`, `react-best-practices` | Referenced from the **Definition of Done** for the files it governs, not the Toolkit list — it's a gate, not a tool |
| **MCP / integration** | Stitch, Figma | Scope + install; already covered by [Design System](design-system-pattern.md) and [Tool Registry & Safety](tool-registry-pattern.md) |
| **Meta-discovery** | `find-skills` | The escape hatch: "need something not listed? run `find-skills`" — this is what keeps the list short |

## Recommend by project shape, not everything to everyone

A Toolkit that lists 30 capabilities is noise. Bless a **small core (≤ 3–6)** matched to the project, and delegate open-ended discovery to `find-skills`:

- **Any project:** `verify` (drive the change before done), `diagnose` (hard bugs), `code-review` (review the diff)
- **Feature/bugfix work:** `tdd`
- **UI / frontend:** the full UI/UX loop — see [Design System](design-system-pattern.md) (`DESIGN.md` → generate → review-gate → verify)
- **Long / token-heavy sessions:** `caveman`
- **Restraint enforced always-on:** `ponytail` via `ponytail-resolve`
- **Umbrella of service repos:** [Multi-Service](multi-service-pattern.md)

These are *examples of the shapes*, not a fixed roster — pick what fits the project and the user's actual workflow.

## Prefer a curated suite to one-off skills

Many on-demand engineering skills ship as a single vetted suite — installing one is faster and more coherent than sourcing each via `find-skills`. The reference example is [`mattpocock/skills`](https://github.com/mattpocock/skills) (`npx skills@latest add mattpocock/skills`): a full workflow loop — grill → spec → tickets → implement → review — plus `diagnosing-bugs`, `tdd`, `code-review`, `research`, and `domain-modeling`. Bless the subset that fits the project in the `## Toolkit` fold-in and let the suite own its updates.

A suite **composes with the harness, it doesn't replace it**: the harness readies a repo (instruction file, state, verification, scope); the workflow skills drive work *inside* it. And **reference a suite, don't vendor it** — copying an actively-maintained skill set into your own harness means re-syncing it by hand forever and losing upstream fixes.

## Availability: assume it might be missing

A harness can name a skill the environment hasn't installed. Two rules keep that from breaking:

1. **Give the get-it path inline** (precedent: the `claude mcp add stitch …` line in the design pattern). For skills, the general path is `find-skills` (discovers *and* installs), or a direct `npx add-skill <source> --skill <name> --global` when the source is known.
2. **Degrade gracefully.** If a listed skill is absent, the agent proceeds without it and notes it — the Toolkit is leverage, not a hard dependency. Same ethos as "if the design.md CLI isn't available, the file still works as prose."

## The fold-in (the sample section)

Add one section to the generated `AGENTS.md`/`CLAUDE.md`, right after Required Artifacts. Keep it a table; trim rows to the project's shape. This is the whole artifact — copy, cut, adjust the get-it column to the user's install source:

```markdown
## Toolkit — capabilities to reach for

Extend how you work here. Invoke a skill when its trigger matches; **don't reinvent
what a listed skill already does.** If one isn't installed, get it (below) or run
`find-skills` to locate an equivalent, then proceed — these are leverage, not blockers.

| Capability | Reach for it when… | Get it |
|---|---|---|
| `verify`      | before committing any non-trivial change — exercise the flow end-to-end | find-skills |
| `diagnose`    | a hard bug or perf regression a quick read won't crack | find-skills |
| `tdd`         | building a feature or fixing a bug test-first | find-skills |
| `code-review` | reviewing the working diff before marking done | find-skills |
| `caveman`     | long / expensive session — compress replies to save tokens | find-skills |
| `find-skills` | you need a capability not listed here — discover & install it | built-in |

**Always-on (not invoked):** `ponytail` enforces minimalism via hooks — install with `ponytail-resolve`.
**Bulk install:** most of the above ship together as `npx skills@latest add mattpocock/skills`.
**UI work:** follow the Design section's full UI/UX loop (DESIGN.md → review with
`web-design-guidelines` / `react-best-practices` → verify the rendered screen).
```

Doing it mechanically is the natural next script step — a `--toolchain` flag on `create-harness.mjs` filling a `{{TOOLKIT_SECTION}}` placeholder, exactly parallel to how `--design` fills `{{DESIGN_SECTION}}`. Until then it's a documented hand-fold.

## Curation discipline (this is what keeps it useful)

- **≤ 3–6 blessed capabilities.** The moment the list needs scrolling, it's a catalog, not a harness. Cut to the ones with real leverage for this project; `find-skills` covers the long tail.
- **Don't become a marketplace.** harness-creator's job is to make *this project's* agents effective, not to maintain a global skill index. Recommend a curated core; delegate discovery.
- **On-demand vs always-on stay separate.** A skill the agent chooses to call belongs in the Toolkit table. A behavior that must run every turn belongs in `settings.json` hooks — listing it as "a skill to invoke" guarantees it gets forgotten.

## Why this isn't a scored subsystem

Like design and multi-service, the Toolkit is conditional and taste-driven — don't add it to the five-file structural score. The real signal isn't "does a Toolkit section exist," it's "did the agent actually reach for `diagnose` on the last hard bug instead of flailing." Measure it in a real session, not a file check.

## Related patterns

- [Design System](design-system-pattern.md) — the UI/UX capabilities the Toolkit points to (full loop).
- [Skill Runtime](skill-runtime-pattern.md) — *authoring* a reusable workflow as a skill (the supply side; this pattern is the demand side).
- [Tool Registry & Safety](tool-registry-pattern.md) — scoping MCP tools an agent may call.
- [Minimalism & Restraint](minimalism-restraint-pattern.md) — where `ponytail` (always-on) comes from.
