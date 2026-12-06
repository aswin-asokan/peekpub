---
name: code-review
description: >-
  Review PeekPub code changes, a branch, a PR, or the full Flutter repository.
  Trace regressions in package browsing, search and pagination, localization,
  navigation, outbound links, and platform compatibility, then write a review report.
---

# Code review for PeekPub

Read the root `AGENTS.md` and applicable nested guidance. Keep the review read-only apart from the report unless the user asks for fixes. Prioritize concrete regressions and merge risks.

## Set the scope and baseline

- For local edits, use `HEAD` as the baseline and include staged, unstaged, and relevant untracked files. For a branch or PR, use its requested base and merge-base semantics, such as `git diff --merge-base <base> HEAD` for the checked-out head. Use exact supplied refs where applicable. If the needed base is unavailable, resolve access or request the missing ref before attributing findings to that diff.
- For a full review, use the project map in `AGENTS.md` and inspect the app, tests, and relevant runner and dependency configuration. Keep the scope explicit.
- Trace each candidate through the enclosing code, callers, and relevant data or widget lifecycle. For a diff, confirm whether the change introduces or worsens the problem. Summarize relevant pre-existing issues as baseline context.

## Check the risks that apply

- **Search and pagination.** Check rapid typing, clearing search, a late response from the previous query, repeated scroll triggers, retry, and the end of the list. Confirm that results, loading/error state, and page counters belong to the active request.
- **Package details.** Check how missing or partial pub.dev metadata is parsed and displayed, and how failed fetches are handled. Trace externally supplied links through validation and launching. Redact sensitive information in evidence.
- **State and navigation.** Check disposal of timers and controllers, work completing after a screen closes, and return from settings or package details to the original search state.
- **Localization and UI.** Verify ARB key and placeholder parity when strings change. Check locale restoration, generated delegates, text scaling, and long translated text in narrow layouts. Look for focused coverage when a regression would otherwise go unnoticed.
- **Builds and plugins.** Check relevant SDK constraints, lockfile and registrant changes, and platform configuration. Pay attention to native-only APIs reached from web, sharing and URL launching on the affected platforms, and changed application identifiers or preferences.
- Run applicable analyzer, format-check, and Flutter test commands sequentially using the repo guidance. Record the commands, results, and any host or toolchain limits.

## Write the report

Save one dated report under `docs/agentic_reviews/` following the filename rules in `AGENTS.md`, or use the user's requested path. Include the scope, baseline or commit, checks and results, and a brief summary. List confirmed findings by severity.

- **Must-fix** blocks a merge due to a confirmed build failure, exposure of sensitive data, or a serious regression in a supported platform or core user flow.
- **Important-fix** covers a concrete correctness, reliability, accessibility, or test gap with meaningful impact.
- **Nice-to-have** covers a low-risk improvement with a specific benefit.

For each finding, include the impact, exact file and line, an actionable recommendation, and whether evidence came from tracing the code, running a check, or both. Include the trigger and expected behavior for timing or navigation issues. Group duplicate symptoms under their shared cause.

Use **Needs confirmation** for unresolved candidates and name the missing evidence. Use **Accepted exceptions** for relevant documented trade-offs and link their rationale. State when there are no confirmed findings. Summarize the highest-priority findings and verification gaps in chat and link the report.
