# Slice 00 — Open-Source Docs & Knowledge Base

**Status:** approved by owner, in progress
**Roadmap:** `docs/plans/roadmap-mvp.md` — scope S0

## Goal

The repo reads as a real open-source project before the first line of
product code: AGPLv3 license, meaningful README, contribution/security
guides, changelog, and — critically — **English versions of the four
founding specs** committed under `docs/`, feeding the Qdrant knowledge
base so every later slice plans against EN sources.

## Evidence base

- Global rules: committed docs are English-only; RU concept files in the
  repo root stay local-only drafts.
- openglass templates (pattern reference): LICENSE, CONTRIBUTING.md,
  SECURITY.md, CHANGELOG.md formats — adapted, not copied verbatim where
  product facts differ.
- Vectorization pipeline already live: `glassdrops_docs` collection,
  CI workflow re-vectorizes `docs/**` on push.

## Scope

In: LICENSE, README rewrite, CONTRIBUTING, SECURITY, CHANGELOG,
EN translations of the 4 specs, knowledge-base refresh, .github issue
templates.

Out: API/architecture docs that describe *implemented* behavior (they
arrive with the code in S1+), release pipeline, GitHub project board
setup (task_agent, when issues start).

## Ordered tasks (role · area · done-when)

1. **documentation_agent** — legal/community files:
   - `LICENSE` — AGPLv3 verbatim
   - `CONTRIBUTING.md` — adapted: EN-only rule, AGPL headers, tests, CI,
     zero-persistence invariant as a contribution constraint
   - `SECURITY.md` — reporting via private advisories; scope tuned to
     GlassDrops (E2EE engine, signaling, RAM relay, initData validation,
     anti-abuse)
   - `CHANGELOG.md` — Keep-a-Changelog skeleton, Unreleased section
   - **commit boundary:** "license and community docs"
2. **documentation_agent** — README rewrite (EN): positioning, feature
   list (free MVP scope), architecture one-pager, badges/links, license
   note, OpenGlass attribution (`Powered by OpenGlass E2EE`)
   - **commit boundary:** "readme"
3. **documentation_agent** — EN translations of the founding specs,
   faithful, structure-preserving:
   - `docs/concept.md` ← `concept-tma-drop.md`
   - `docs/architecture/runtime-topology.md` ← `runtime-and-server-topology.md`
   - `docs/monetization.md` ← `monetization-and-infra.md`
   - `docs/anti-abuse.md` ← `anti-abuse-and-dashboard.md`
   - **commit boundary:** "english translations of founding specs"
4. **task_agent** — `.github/ISSUE_TEMPLATE` (bug/feature) adapted from
   openglass, plus config pointing security reports to advisories
   - folded into commit 1 if trivial
5. **knowledge_agent** — knowledge-base refresh:
   - vectorize `docs/` (EN specs + plans) into `glassdrops_docs`
   - verify search quality on 2–3 probe queries
   - codegraph re-index (still empty of code — expectation documented)

## Acceptance criteria

- `LICENSE` byte-identical to AGPLv3 reference text
- No RU text in committed files (`grep -P '[\x{0400}-\x{04FF}]'` clean on
  tracked files; RU drafts stay untracked in root)
- README renders correct product facts: free MVP scope only, no promises
  of paid tiers beyond "planned/fake-door"
- Translations complete: all sections of the 4 sources present, contract
  JSON examples preserved byte-for-byte
- `glassdrops_docs` contains chunks of the EN docs; probe search returns
  them above the RU originals

## Security/privacy boundaries

- SECURITY.md must not promise response SLAs we can't keep — mirror the
  openglass 72h-acknowledge wording
- Translations must not alter numeric limits/contract fields — spec drift
  is a security-relevant failure mode (rate limits, TTLs, JWT claims)

## Notes

- The RU originals in repo root remain the owner's reference copies;
  EN files are the committed canon. Where the two ever disagree, the
  owner decides — spec changes go through plan docs, not silent edits.
