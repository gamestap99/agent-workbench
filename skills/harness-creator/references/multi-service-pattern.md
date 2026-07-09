# Multi-Service (Umbrella) Pattern

The five core subsystems harness **one repo**: where to start, what's in scope, how to verify, how to resume. A large system split across several repos — `fe`, `be`, `worker`, a shared schema — has a failure they don't cover: **boundary drift**. One repo changes a job payload, an enum, or a response shape; the repo on the other side of that seam never hears about it. No `feature_list.json`, no test suite, no compiler in any single repo catches a contract that two repos are supposed to share. This is the dominant failure mode of multi-service work, and it lives *between* repos, where no per-repo harness looks.

## When it applies

Detect an **umbrella**, don't assume one. The target is a multi-service workspace when the folder you're pointed at is a *parent directory* whose children are each their own repo — multiple sibling dirs, each with its own `.git`, its own manifest (`package.json` / `composer.json` / `pubspec.yaml`), and often its own `AGENTS.md`/`CLAUDE.md`. The parent itself is usually **not** a git repo. A monorepo with packages is a weaker version of the same shape (one `.git`, many manifests) — the contract layer still applies; the routing layer matters less.

If it's a single repo, ignore this file — the five subsystems are the whole job.

## What the umbrella needs (and what it must NOT get)

Two hand-authored artifacts at the workspace root, and nothing else:

| Artifact | Is | Is not |
|---|---|---|
| `CLAUDE.md` (or `AGENTS.md`) | System map + routing to each service's own harness + cross-cutting invariants | A manual; a copy of any service's rules |
| `CONTRACTS.md` | The **seam map**: who talks to whom, over what, source of truth per boundary | A copy of schema detail that already has a machine-readable home |

**Do not scaffold `feature_list.json`, `progress.md`, or `init.sh` at the workspace level.** State and verification belong to each *service* — they already have (or need) their own. A second, workspace-level tracker becomes a rival source of truth that drifts from the real one. `validate-harness.mjs` already refuses to score these as defects on a workspace target (it prints a caveat); the create side of the same rule is: **harness the seams, not the umbrella.** Run `create-harness.mjs` *inside* each service that still lacks a harness — never at the parent.

## The contract map is the whole point

`CONTRACTS.md` is to a multi-service workspace what `progress.md` is to a single repo: the artifact that stops drift.

> **One source of truth per boundary.** Where a boundary already has a machine-readable schema (`.proto`, `schema.graphql`, an OpenAPI file, a shared types package), `CONTRACTS.md` *points to it* and copies nothing. Hand-write only the boundaries that have **no** schema of their own — which, in practice, is almost always the queue/event layer.

Prose re-describing an OpenAPI spec drifts from it within a sprint. The value of the file is concentrated where no compiler is watching: async messages between services. So the map is a routing index — "fe→be: REST, see `be/openapi.yaml`; be→worker: queue, message shape written *here* because nothing else holds it." Lead with a one-row-per-seam table (boundary · mechanism · source of truth · producer · consumer · status), then a short section per seam.

## The recurring drift points (check every one)

Observed across a real six-service deployment; these are where seams silently break:

1. **Duplicated DTO / job / message classes.** When a producer and consumer live in different repos, the payload contract is often a class *copied into both* under the same name. That duplication *is* the contract — changing a field in one repo without the other deserializes wrong at runtime, with no test or compiler to catch it. Record it explicitly: "edit both."
2. **Re-declared enums / constants.** Shared enums (states, types, roles) get hand-copied into each service. One canonical definition, N drifting copies. Name the canonical home and list the values in `CONTRACTS.md` so a diff is visible.
3. **Endpoint base URLs computed in client code.** Frontends often build the API base URL in code rather than reading a shared config, so changing a host/prefix means editing each client by hand. Flag it as fragile and list every place that hardcodes it.
4. **One job, two mechanisms.** A capability implemented two ways (e.g. two notification paths) drifts as only one gets maintained. If the map surfaces two paths for the same job, that's a finding, not a footnote — record which is live and which is unwired, and raise the "which one wins?" decision.

## Cross-cutting invariants and cross-service work

Put in the workspace instruction file the rules that only exist *between* services:

- **Change a boundary → update both sides and `CONTRACTS.md` in the same change.** No cross-repo compiler exists; this discipline is the substitute.
- **Open the agent at the right level.** Umbrella root for cross-service work (so one session sees every side of a seam); the service folder for internal work (so its own harness loads and its context isn't diluted).
- **Cross-service features have no central tracker** — that would be the workspace state file you deliberately didn't create. Instead, add the feature to *each* affected service's `feature_list.json` and tie the fragments together with a shared tag in the description (e.g. `[xproj:leave-v2]`), so a later session can find every piece.

## Why this isn't a scored subsystem

Like design and restraint, the umbrella layer is conditional — it exists only when the target is multi-service, so don't add it to the five-file structural score. The real signal isn't "does `CONTRACTS.md` exist," it's "did the last cross-boundary change touch both sides." Measure it with a real cross-service task, not a file-presence check.

## Guardrails

- The umbrella harness **routes**; it never restates a service's internal rules. Each service's own `AGENTS.md`/`CLAUDE.md`/`DESIGN.md` stays authoritative for its inside.
- Keep `CONTRACTS.md` a map, not a manual. When it starts duplicating a schema file, delete the duplication and link instead.
- Don't `git init` the umbrella or scaffold shared state uninvited — the parent folder being un-versioned is a valid choice, not a defect to fix.

## Related patterns

- [Gotchas](gotchas.md) — single-repo failure modes; several (rule/state lifetime, async operations) recur at the seam.
- [Design System](design-system-pattern.md) — a per-service concern; a frontend in the umbrella still gets its own `DESIGN.md`.
- [Multi-Agent Coordination](multi-agent-pattern.md) — orchestrating agents *across* the services once the map exists.
