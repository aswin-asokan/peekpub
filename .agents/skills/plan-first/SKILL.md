---
name: plan-first
description: >-
  Plan PeekPub changes before implementation when asked to plan first, clarify
  requirements, or wait for approval before coding. Write a repo-grounded
  plan, resolve blocking decisions, and wait for explicit Go before editing code.
---

# Plan first for PeekPub

Use this workflow for requests such as planning a package search change, a locale or preference migration, or a Flutter plugin upgrade before implementing it. Read the root `AGENTS.md` for project conventions and plan filenames.

## Draft the plan

Inspect the applicable code, tests, and configuration before writing the plan. Check the working tree and verify the existing paths and symbols you cite. Write the dated plan under `docs/agentic_plans/` or at the user's requested path. During planning, keep changes confined to the plan.

Include the goal and expected behavior, the current state, the affected files and symbols, implementation steps and scope boundaries, and a verification plan. Add risks or prerequisites that affect correctness, feasibility, or the user's decision. Use only the relevant areas below.

- **Browse and search**. Trace `Home`, `PackageService`, and request/result ownership for debouncing, pagination, retries, and stale responses.
- **Package details and navigation**. Trace how a selection becomes a detail route, how models decode pub.dev responses, and what state users return to when they go back. Include URL validation and failure handling if outbound links change.
- **Settings and localization**. Check `lib/main.dart`, the relevant screens, `lib/l10n/`, and `test/language_page_test.dart`. Plan for all four locales and for existing values of `language_code`.
- **UI and platform changes**. Identify the theme, shared widgets, assets, and viewports involved. For SDK or plugin changes, list affected runners, dependency or generated changes, and host-appropriate verification commands.

End the draft with **Open Questions** and **Decisions (Confirmed)**. List only decisions that block a material part of the approved scope. Number each question and give a recommended answer and one sentence of reasoning when a safe recommendation exists. Accept replies such as `all recs`, `Q2 B`, or `all recs except Q2 B` when using numbered questions with lettered options. Record reversible assumptions in the plan.

## Finalize and wait for Go

Share the plan link and surface the blocking decisions. When the user responds, re-read the plan, update the affected sections, and move resolved questions to **Decisions (Confirmed)**. Once the questions are resolved, mark **Open Questions** as `None for this phase.` and tell the user the plan is finalized.

Wait for an explicit `Go` or equivalent approval to implement the finalized plan. A response that only resolves choices or accepts recommendations closes those questions. For a plan-only request, finish when the plan is delivered.

## Implement the approved plan

After Go, re-read the plan and check for unresolved questions. For multi-phase work, keep a **Live Progress Tracker** checklist as the final section. Update it after each phase and before a handoff. Record material discoveries above it. If a discovery requires changing approved scope, user-facing behavior, dependencies, or platform support, revise the plan and confirm the change before proceeding with that work.

Run the relevant checks sequentially as described in `AGENTS.md`. Report the exact verification performed and anything still unverified.
