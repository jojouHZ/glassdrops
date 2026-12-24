# Relicensing Guide: AGPLv3 → Prosperity Public License 3.0.0

**Purpose:** step-by-step instructions for applying the same licensing
change in the **OpenGlass** repository. Written after completing the
migration in GlassDrops (2026-12-24) — includes the pitfalls actually
encountered. Hand this document to the openglass agent as-is.

## License facts

- **Licensor (copyright holder of record):** Suleimanov Roman Muzafeddinovich
- **Commercial licensing contact:** jojou112@gmail.com
- **Canonical license text:** https://prosperitylicense.com/versions/3.0.0
- **SPDX identifier for file headers:** `LicenseRef-Prosperity-3.0.0`
  (Prosperity is not on the SPDX license list; `LicenseRef-` is the correct form)
- **Copyright line:** `Copyright (C) <year> Suleimanov Roman Muzafeddinovich and contributors`

## Why Prosperity and not AGPLv3 / PolyForm-NC / MS-RSL

- AGPLv3 does NOT prevent commercial use — a better-funded team can
  legally commercialize the project (they must publish changes, but they
  can still outrun the original).
- PolyForm Noncommercial blocks even a 30-day commercial evaluation —
  worse for adoption by exactly the companies that should become paying.
- MS-RSL is look-but-don't-touch: kills contributions, forks for learning,
  and community adoption.
- Prosperity 3.0.0 is the hybrid: free forever for noncommercial use,
  30-day commercial trial, paid license after. Honest cost: the project is
  no longer "open source" in the strict OSI sense — it is source-available.
  Positioning must say so plainly.

## Preconditions (verify before starting)

1. **No external contributors yet** — relicensing requires all copyright.
   If outside contributions exist, you need a CLA/CTA from each or you
   cannot relicense their parts. Both projects currently have a sole
   copyright holder, so the window is open NOW; it closes with the first
   merged external PR.
2. All outstanding branches merged or recreated after the change.

## Step-by-step

1. **Replace `LICENSE`** with the Prosperity 3.0.0 text; fill in:
   `Contributor: Suleimanov Roman Muzafeddinovich`,
   `Source Code: <repo URL>`, and a commercial-licensing contact note
   (`jojou112@gmail.com`) above the license body (do not alter the license
   text itself).
2. **Rewrite file headers everywhere:**
   - `Copyright (C) <year> ...` → the copyright line above
   - `SPDX-License-Identifier: AGPL-3.0-only` → `LicenseRef-Prosperity-3.0.0`
   - **Pitfall:** copyright years vary (2025 vs 2026) and some files have
     NO header at all (`vectorize_docs.py` had none) — grep for
     `Copyright` after the sed pass, not just for AGPL.
   - **Pitfall:** the license-header CI check only covered `.go/.ts/.vue/.mjs`
     — extend it to `.py/.sh/.html` or the misses stay invisible.
3. **Update the header-check script pattern** to `LicenseRef-Prosperity-3.0.0`.
4. **README License section:** honest source-available positioning
   (copy the wording from the GlassDrops README — explains who pays what
   and why the license exists).
5. **CONTRIBUTING: add the dual-licensing contributor grant** — critical:
   without it, commercial licenses cannot be sold once external PRs merge.
   Copy the clause from GlassDrops `CONTRIBUTING.md` ("Contributor
   licensing terms"): contribution inbound under Apache 2.0 + grant to the
   licensor to relicense as part of the project, including commercially.
6. **CHANGELOG entry** describing the change and the clean-relicensing window.
7. **Grep the whole repo for residuals:** `AGPL`, `Affero`, old copyright
   lines — including `.github/workflows`, `.golangci.yml`, `Makefile`,
   `docker-compose.yml`, issue templates, and historical plan docs.
   Decide per file: prescriptive references must change; purely historical
   records of past states may stay.
8. **Local-only files:** `AGENTS.md` rule 4 and `.devin/skills/*` license
   references — these are gitignored in both repos but agents read them;
   inconsistent rules produce inconsistent agent output.
9. **Dependabot/automerge:** no interaction — licensing is not a dependency.
10. **GitHub repo metadata:** the license badge will show "Unknown" or
    "View license" — GitHub does not detect Prosperity. Expected, not a bug.

## Verification

- `grep -ri "agpl\|affero" $(git ls-files)` → empty (excluding lockfiles)
- license-header check passes on every committed source file
- the PR passes the full CI including the policy job

## Notes for the openglass repo specifically

- openglass has more Go files and `internal/codegraph` tooling — check
  generated/vendored files are excluded from header rewriting.
- openglass ships `cmd/ogadmin` and a public API openapi yaml — headers
  there too.
- If openglass has external users already (it is further along), add a
  short migration note in the README release notes section.
