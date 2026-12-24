# Agent-configs roadmap

Date: 2026-12-24
Branch: `roadmap/initial`
Companion: [AUDIT.md](AUDIT.md). Audit IDs (P-, PR-, FL-, DUP-, C-, D-) refer to that file.

This roadmap plans work. It changes no config, script, or test. Each phase names its gate, its tasks, and its exit test.

## Summary

1. Owner review of the audit comes first (Phase 0). Every later phase waits on it.
2. Two items are time-bound. The Claude folder dependency (C-07) must be fixed before 2027-01-05. The personal items in the public repo (C-05) are a privacy issue and should move first.
3. The public repo gets cleaned before it grows. Growth rules (Phase 3) and split rules (Phase 4) come next, so new items land in the right place.
4. Fleet and Nova consume these files later (Phase 5). Nothing in Phases 1 to 4 depends on Fleet or Nova.
5. The Dell rollout (Phase 6) runs only after the audit review and after the personal items are settled. It does not start from this document.

## Phase 0: Owner review (gate for all phases)

Goal: the owner reads AUDIT.md and answers the open decisions.

Tasks:

- 0.1 Read AUDIT.md, including the counts and the duplicate and conflict lists.
- 0.2 Answer D1 to D12 in AUDIT.md. Record each answer as a comment on the PR or in a follow-up note.
- 0.3 Decide D5 first (the Claude folder dependency). Its date is 2027-01-05.
- 0.4 Decide D10 facts for the Dell (OS, shell, which agents are installed, whether an SSH key exists on that machine).

Exit: every decision is answered, or the owner says which ones wait.

## Phase 1: Public repo cleanup

Goal: remove duplicates and contradictions in the public repo. Add no new items.

Gate: Phase 0 answers for D1, D2, D3, D4, D11.

Tasks:

- 1.1 Move the personal items out of the public repo (C-03, C-05, D1). Do it in two steps.
  - Step A: copy P-05, P-06, P-07, and P-12 into the private overlay under the same layout. Run the private tests. Confirm the private stow path works.
  - Step B: after the owner approves, remove the four items from public. Update the public README and the catalog READMEs in the same change.
  - Git history keeps the old text. A history rewrite is a separate task that needs the owner's approval.
- 1.2 Make `packages/agents/.agents/AGENTS.md` (P-01) safe without the optional voice skill (C-04). Change the my-writing-style line to "if installed". Remove the default install of P-06 from the README manual install block and from `tests/apply.sh`.
- 1.3 Replace the owner's name in public text with `{{OWNER_NAME}}`, as the vault template already does (C-05, D11). Affects P-01, P-03, and any line that names the owner.
- 1.4 Resolve the adapter rule (C-01, D2). Choose one path:
  - Path A: keep the inline invariant block. Fix the P-01 header to say adapters must include it.
  - Path B: generate P-02 and P-03 from one template. Change the test to check the generated output.
  - Either way, remove the duplicate prose outside the required block (DUP-12).
- 1.5 Fix the MCP launcher rule (C-02, D4). Add an exception line to P-01 for MCP launchers, or test and switch to `bunx`.
- 1.6 Pick one dash rule (C-10). Put it in P-01: no em dashes and no en dashes. Change P-06 to say "use a period, comma, or colon" instead of a spaced hyphen.
- 1.7 Merge the duplicate rule text into one home (DUP-01 to DUP-11). The homes are listed in AUDIT.md under each DUP group. Adapters and vault start pages keep one line that points to the home.
- 1.8 Decide the catalog rules (C-09, D3). Either wire them in (one include line per agent) or retire `catalog/rules/` after 1.7. Do not leave installable rules that nothing reads.
- 1.9 Move the onboarding skill out of a root dot directory (C-13, D8). Suggested path: `docs/onboarding/SKILL.md`. Update the README prompt and the test that checks it.
- 1.10 Fix doc drift: README "zero templates" and "future" wording (C-16), the stale `docs/spec/releases.md` reference (C-17), the git identity wording (C-14, D12), and the two rules that pull apart (C-18).
- 1.11 Build one machine-local list (DUP-13). README holds it. P-01 and the setup skill point to it.
- 1.12 Replace the repeated install commands with links to the README (DUP-14).

Exit test:

- `python3 -m unittest discover -s tests -v` passes. It must still check every item, its README row, and the vault template.
- `bash tests/apply.sh` passes in a throwaway home.
- A grep for each duplicate group in AUDIT.md finds one home, plus pointers.
- No personal name, path, or Gmail reference remains in public files, except placeholders.

## Phase 2: Private overlay cleanup

Goal: fix the private overlay's own conflicts, and make sure it does not depend on Claude.

Gate: D5 answered. Phase 1.1 step A done if the private items move.

Tasks:

- 2.1 Fix the Claude folder dependency (C-07, D5). Before 2027-01-05, move the procedure file that PR-05 reads to a folder that will stay (for example a Gemini folder, if the owner agrees), then point PR-04 and PR-05 there. Or retire both sidecars. The owner decides.
- 2.2 Add an Activity-log exception for sidecars, or change PR-05 to log one line (C-06, D6). Either way, the vault rule and the sidecar prompt must agree.
- 2.3 Render the shared grant block from one template, or add a test that the four copies match (DUP-17).
- 2.4 Keep the private catalog free of names in public-facing text. Private files may hold names. Their README should say so.
- 2.5 Align the private CI with the public CI pins (DUP-16). Share one pin list. Update both repos together.
- 2.6 Put the retirement note in the private vault registry, not in the public template (C-08). The private vault owner decides the wording. This session does not edit the vault.

Exit test:

- The private test suite passes (3 tests today, more after 2.3 and 2.4).
- `python3 scripts/apply-templates.py --dry-run --target <throwaway home> --machine testbox` renders with no placeholders left.
- No private sidecar reads `AI/Claude/` after the owner's chosen cut-over date.

## Phase 3: Catalog growth rules

Goal: a repeatable way to add an item so the catalog does not grow duplicates or mistakes.

Gate: Phase 1 done, so the rules describe a clean catalog.

Intake checklist for any new item (skill, rule, sidecar, MCP template, or vault file):

1. Classify the item. Public means generic, with no personal, work, client, or host data. Private means anything else. If unsure, make it private.
2. Give it one home. The item has one source path. No copy goes into another file, except a pointer line.
3. Name its kind: skill, rule, sidecar, MCP template, or vault file. A new kind needs an owner decision and a README section first.
4. Check the format. Skills need frontmatter with `name` and `description`. Sidecars need `builtin`, `args`, `display_name`, `description`, and at least four args. MCP templates need `mcpServers` with the server name.
5. Run the hygiene gate. No secrets, no email addresses, no user home paths, no em or en dashes, no personal names in public. The test already checks most of these.
6. Add a README row. The test checks that each directory has a row. Keep it.
7. Name a consumer. A rule must be read by an adapter, AGENTS, or the vault. Otherwise it is a reference item, and the README must say so.
8. Scope the sidecar. State the schedule, the timezone, the permissions, and the output folder. A sidecar must not read a retired agent's folder.
9. Check for duplicates. Search both repos for the item's key phrases before adding. Link to the existing home instead of copying.
10. Add to the apply test only if the item should be covered by the throwaway-home test.
11. Use a conventional commit title. The version cap stays at 0.x until the owner decides otherwise (`scripts/check-version-cap.py`).

Growth controls, to add later (not started):

- A script that builds the README tables from the directories, so the table cannot drift. Owner approval first, since it adds code.
- A name check across both repos, so a private item never shares a name with a public one.

Exit test: a new item goes through the checklist in one pull request, with the tests passing and no duplicate found by search.

## Phase 4: Public and private split rules

Goal: one written set of rules for what goes where. These rules bind both repos.

Gate: Phase 1.1 decision (D1) answered.

Rules:

- R1. Public holds generic, reusable config with no personal, work, client, or host data.
- R2. Private holds personal, work, client, and host-specific items. That includes voice profiles, job-search material, personal mail checks, and any sidecar that reads a machine path.
- R3. Nothing copies from private to public. Promoting an item to public needs owner approval and a full scrub.
- R4. Names are unique across both repos. Add a check in Phase 3 (growth controls).
- R5. Public text names the owner only as a placeholder (`{{OWNER_NAME}}`). Private text may name the owner.
- R6. Secrets never go in either repo. Both repos keep the gitleaks scan.
- R7. Machine-local files never go in either repo. The list is in README (DUP-13).
- R8. Public install works without the private overlay. The private overlay only adds to a public install and never replaces a public file.
- R9. Public docs may point to the private overlay by name, but must not describe private items.
- R10. A private item that depends on a retiring agent gets a dated owner note in the private vault. It does not go in the public repo.

Exit test: each item in AUDIT.md has a split label (public or private), and the label matches R1 and R2.

## Phase 5: Fleet and Nova consumption (later; not started)

Goal: let Fleet (and later Nova) read these files without copying them by hand. Fleet is the owner's manager. Nova is a separate agent project. Neither is needed for Phases 1 to 4.

Gate: Phases 1 to 4 done. Fleet owner rulings on the points marked "Fleet ruling" below.

Facts from the Fleet docs (read in full from the clone, version 0.10.0):

- Skills live at `.agents/skills/NAME/` in the content repo and install to `~/.agents/skills`. This matches this repo's skill target. Good.
- Whole instruction files (such as `AGENTS.md`) stay ordinary content. This matches how this repo installs `~/.agents/AGENTS.md`.
- Rule sets are declared items (one Markdown file each). Fleet copies them. It never edits them.
- Fleet owns the Claude and Gemini settings files it writes, and refuses a file that content also manages (CONTENT-CONTRACT, "Shared files" rule 6).
- Fleet's Antigravity entry goes in `mcp_config.json`. Fleet's Claude and Gemini plugin listings go in `settings.json` files.
- Fleet's six item kinds are skills, rules, servers, connectors, plugins, and hooks. Sidecars are not a kind.
- Fleet's domains are `core` (always applied), plus one domain per machine (for example `personal` or `work`).

Tasks:

- 5.1 Fix the ownership conflicts (C-11, C-12, D7). Recommended: Fleet owns the settings and MCP files it writes. This repo stops listing them as machine-local-never-managed and stops suggesting that its stow packages write them. This repo's adapters never write those files. Fleet ruling needed on Claude's plugin listing.
- 5.2 Decide the layout (C-13, D8). Recommended: keep `packages/` as the stow root. Put catalog items in `catalog/` and declare them in a `fleet.toml` `paths` list. Do not let the repo's onboarding skill sit in a root dot directory.
- 5.3 Map items to Fleet kinds:
  - Skills (P-04, P-05, P-06, P-07): Fleet skill content. Scope by `domains` only, as the Fleet docs say.
  - Rules (P-09, P-10, P-11, and the merged P-01 text): rule sets, with one `file` each. Do this only if C-09 is resolved by wiring them in.
  - MCP templates (P-13, P-14, P-15): declare as `agents.mcp` items, with `transport`, `command`, and `args`. Secret values stay in `secrets`. Fleet ruling needed on whether templates should be declared or left as reference.
  - Sidecars (P-12, PR-01 to PR-06): no Fleet kind. Fleet ruling needed (D9). Until then, keep sidecars on the current stow path, outside Fleet.
  - Vault files (P-17 to P-40): not Fleet's job. Keep them with the vault setup in `templates/`.
- 5.4 Map domains (Fleet ruling needed). Public items map to `core`. Private personal items map to `personal`. Work and client items, if any, need their own content repo and domain. Keep the private overlay as a separate Fleet content repo. Do not mix public and private in one manifest without an owner decision.
- 5.5 Keep the pointer model. Fleet writes the Claude rules link at `~/.claude/rules/fleet.md`. This repo's `~/.claude/CLAUDE.md` stays a plain file that Fleet does not manage (Fleet's shared-file rule 6).
- 5.6 Test in three steps. Each step uses a copy of the repo, never the live home.
  - Step A: run the Fleet plan (dry run) against a copy of the repo with a fixture manifest.
  - Step B: apply to a throwaway home (`HOME` set to a temp folder).
  - Step C: run the Fleet status and diff. Expect no drift.
- 5.7 Keep Fleet and this repo one-way. This repo must not depend on Fleet to install. Fleet reads the repo, not the other way round.

Nova (separate agent project, not described in the sources beyond the Fleet docs):

- Nova can read the same plain files (TOML, Markdown, skill folders). It needs no Fleet code. The Fleet design says this on purpose (AGENT-MODULE, section 5).
- Nova needs its own render root and its own scope labels. Map Nova's scopes from `domains`.
- Nova gets no secret values. It reads variable names and references only.
- Open: this audit has no Nova requirements. Before any Nova task, the owner writes a short brief that names Nova's inputs, the scope it needs, and its render root.

Exit test (Phase 5 as a whole): a Fleet dry run and a throwaway-home apply give the same file list as the current stow install, with no conflicts and no drift.

## Phase 6: Dell rollout (runs only after the audit review)

Goal: clone this repo on the Dell, and apply the agreed packages there. The Dell has no clone today.

Gate, all of these:

- Phase 0 done (the audit is reviewed and D1 to D9 are answered).
- Phase 1.1 done, or the owner confirms in writing that the personal items may be installed on the Dell. Do not install P-05, P-06, P-07, or P-12 on the Dell until then.
- D10 facts known for the Dell.

Tasks:

- 6.1 Confirm the Dell facts (D10): operating system, shell (zsh or bash), whether GNU Stow is installed, which agents are installed (Claude, Gemini, Antigravity, or others), and whether the Dell has an SSH key for GitHub. Record them. Do not guess.
- 6.2 Clone the repo. Use SSH: `git clone git@github.com:jeremyspofford/agent-configs.git ~/workspace/agent-configs`. Check out `main` (or the release tag the owner names). Pull with `--ff-only` only.
- 6.3 Choose the packages for the Dell. Core `agents` always. `agents-gemini` and `agents-claude` only for an agent that is installed on the Dell. Skills and rules as the owner chooses. Sidecars only if Antigravity is on the Dell. No private overlay unless the owner names it.
- 6.4 Preview. Run `stow --no-folding -n -v` or `rsync -aiO --dry-run` for each chosen package. Read the output. Check for existing regular files at the target paths.
- 6.5 Back up any existing target file to `~/.local/state/agent-configs-backup-YYYY-MM-DD/` before applying. Show the list to the owner first.
- 6.6 Apply the chosen packages with stow (or rsync). Then run the preview again. It must show no changes.
- 6.7 Check the machine-local files were not touched: `~/.gemini/config/config.json`, `~/.gemini/config/mcp_config.json`, `~/.gemini/settings.json`, `~/.claude/settings.json`, `~/.claude/.credentials.json`. Compare checksums before and after.
- 6.8 Run `bash tests/apply.sh` on the Dell with `REQUIRE_STOW=1` if stow is installed. It uses throwaway homes and does not touch the real home.
- 6.9 Write a short report to the hearth-slate reports folder: what was installed, what was skipped, and why. Do not create any Claude schedule (the global rules say Claude schedules are paused).

Rollback: `stow -D` for each installed package, then restore any backed-up file from 6.5.

Exit test: the Dell shows the chosen packages as symlinks (for stow) or matching copies (for rsync). The preview shows no changes. The machine-local files match their checksums from 6.7.

## Phase 7: Ongoing maintenance

- Release through release-please and conventional commits. Keep the version cap at 0.x until the owner decides otherwise.
- Repeat the audit each quarter, or after a large catalog change. Use the same counts (items, duplicates, conflicts) so the trend shows.
- Keep the CHANGELOG honest. The changelog is generated, so fix the commit title, not the file.
- Review the private overlay's sidecars every quarter for stale schedules and dependencies.

## Open questions for the owner

1. D1: Which personal items move to private? (Recommended: all four.)
2. D2: Adapter design. (Recommended: generate both from one template.)
3. D3: Catalog rules. (Recommended: merge into P-01 and retire.)
4. D4: MCP launchers. (Recommended: an exception line.)
5. D5: The two sidecars that read `AI/Claude/`. (Time-bound. Before 2027-01-05.)
6. D6: Sidecar exception to the daily-note rule.
7. D7: Who owns the settings and MCP files Fleet writes. (Recommended: Fleet.)
8. D8: Where the onboarding skill lives and the Fleet layout.
9. D9: Whether Fleet needs a sidecar kind.
10. D10: Dell facts.
11. D11: Owner placeholder in public text.
12. D12: Which file holds git identity.
