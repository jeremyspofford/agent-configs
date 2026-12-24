# Agent configuration audit

Date: 2026-12-24
Branch: `roadmap/initial`
Scope: three sources, read in full.

1. This repo: `jeremyspofford/agent-configs` (public), at `main` commit `6fb084b`.
2. The private overlay: `jeremyspofford/agent-configs-private`, at `d5066cf`.
3. Legacy Fleet content: `docs/AGENT-MODULE.md`, `docs/CONTENT-CONTRACT.md`, `docs/AGENTS.md`, `agents/manifest.toml`, the root `AGENTS.md`, and the agent test fixtures. The fresh clone is at `76b3ac6`.

This audit recommends changes. It does not change any config, script, or test. Nothing was deleted.

## Time-sensitive item

Claude access ends on 2027-01-05, 12 days after this audit. Two private sidecars read from the Claude vault folder (`AI/Claude/`). See C-07. The owner needs to decide before that date.

## Counts

| Measure | Count |
| --- | --- |
| Config items inventoried | 52 (40 public, 6 private, 6 Fleet) |
| Non-config files, listed for completeness | 22 (16 public, 6 private) |
| Duplicate groups (same rule, skill, or config in more than one place) | 22 |
| Conflicts (sources that disagree, or a rule that contradicts another rule or a test) | 19 (2 high, 9 medium, 8 low) |

Severity used below:

- High: privacy exposure, or a hard date.
- Medium: an agent or a machine can get the wrong behavior or the wrong file.
- Low: wording, stale text, or a dangling link.

Current tests: public suite 16 tests, all pass. Private suite 3 tests, all pass.

## How the sources were read

- Every tracked text file in both repos was read. That covers packages, catalog, templates, docs, CI, scripts, and tests.
- The installed Fleet manager at `~/.fleet/manager` is behind the fresh clone. Its HEAD (`94cd565`) is an ancestor of the clone's HEAD (`76b3ac6`). This audit uses the clone. Three Fleet docs differ between the two (DUP-21).
- The installed `~/.agents/AGENTS.md` and `~/.claude/CLAUDE.md` match the repo byte for byte.
- Not checked: the live Obsidian vault (`~/Obsidian_Vault`). Whether the procedure file that PR-05 reads exists is unverified. It is outside the three sources.

## Inventory

Item IDs: `P-` public, `PR-` private, `FL-` Fleet. "Dup" lists duplicate group IDs (section below). "Conflict" lists conflict IDs.

### Public repo (40 config items)

| ID | Item | Path | Kind | Dup | Conflict |
| --- | --- | --- | --- | --- | --- |
| P-01 | Canonical global rules | `packages/agents/.agents/AGENTS.md` | Core rules | DUP-01, 02, 03, 04, 05, 06, 07, 08, 09, 10, 11, 13, 22 | C-02, C-04, C-05, C-10, C-18 |
| P-02 | Gemini adapter | `packages/agents-gemini/.gemini/GEMINI.md` | Adapter | DUP-01, 02, 03, 06, 07, 08, 09, 12 | C-01 |
| P-03 | Claude adapter | `packages/agents-claude/.claude/CLAUDE.md` | Adapter | DUP-01, 02, 03, 06, 07, 08, 09, 12, 13 | C-01, C-05, C-08 |
| P-04 | Skill: eli5 | `catalog/skills/eli5/.agents/skills/eli5/SKILL.md` | Skill | none | none |
| P-05 | Skill: interview-prep | `catalog/skills/interview-prep/.agents/skills/interview-prep/SKILL.md` | Skill (personal job search) | DUP-01 | C-05 |
| P-06 | Skill: my-writing-style | `catalog/skills/my-writing-style/.agents/skills/my-writing-style/SKILL.md` | Skill (personal voice profile) | DUP-01, 22 | C-03, C-04, C-05, C-10 |
| P-07 | Skill: tailor-resume | `catalog/skills/tailor-resume/.agents/skills/tailor-resume/SKILL.md` | Skill (personal job search) | none | C-05 |
| P-08 | Onboarding skill | `.agents/skills/agent-configs-setup/SKILL.md` | Repo skill (not in catalog) | DUP-13, 14 | C-01, C-13 |
| P-09 | Rule: git-safety | `catalog/rules/git-safety/.agents/rules/git-safety.md` | Rule | DUP-04 | C-09 |
| P-10 | Rule: plain-writing | `catalog/rules/plain-writing/.agents/rules/plain-writing.md` | Rule | DUP-01 | C-09, C-10 |
| P-11 | Rule: security-hygiene | `catalog/rules/security-hygiene/.agents/rules/security-hygiene.md` | Rule | DUP-02, 05 | C-09 |
| P-12 | Sidecar: monthly-subscription-check | `catalog/sidecars/monthly-subscription-check/.gemini/config/sidecars/monthly-subscription-check/sidecar.json` | Sidecar (personal Gmail check) | none | C-03 |
| P-13 | MCP template: context7 | `catalog/mcps/context7/mcp.json` | MCP reference | DUP-18 | C-02 |
| P-14 | MCP template: playwright | `catalog/mcps/playwright/mcp.json` | MCP reference | DUP-18 | C-02 |
| P-15 | MCP template: fetch | `catalog/mcps/fetch/mcp.json` | MCP reference | DUP-18 | none |
| P-16 | MCP schema example | `docs/examples/mcp_config.example.json` | Example | DUP-18 | none |
| P-17 | Vault root rules | `templates/obsidian-vault/AGENTS.md` | Vault | DUP-02, 06, 07, 08, 09, 10, 11 | C-06 |
| P-18 | Vault root pointer (Claude) | `templates/obsidian-vault/CLAUDE.md` | Vault pointer | none | none |
| P-19 | Vault root pointer (Gemini) | `templates/obsidian-vault/GEMINI.md` | Vault pointer | none | none |
| P-20 | Vault root index | `templates/obsidian-vault/INDEX.md` | Vault index | none | none |
| P-21 | Vault AI index | `templates/obsidian-vault/AI/INDEX.md` | Vault index | none | none |
| P-22 | Spaces note | `templates/obsidian-vault/AI/SPACES.md` | Vault | none | none |
| P-23 | Machine index | `templates/obsidian-vault/AI/Machine/INDEX.md` | Vault index | none | none |
| P-24 | Vault checker | `templates/obsidian-vault/AI/Machine/vault_check.py` | Script (vault) | DUP-09 | none |
| P-25 | Help registry | `templates/obsidian-vault/AI/rules/AGENT-HELP.md` | Vault registry | DUP-07, 09 | C-08 |
| P-26 | Rules index | `templates/obsidian-vault/AI/rules/INDEX.md` | Vault index | none | none |
| P-27 | Shared index | `templates/obsidian-vault/AI/shared/INDEX.md` | Vault index | DUP-10 | none |
| P-28 | Skills index | `templates/obsidian-vault/AI/skills/INDEX.md` | Vault index | none | none |
| P-29 | Claude index | `templates/obsidian-vault/AI/claude/INDEX.md` | Vault index | none | none |
| P-30 | Claude start page | `templates/obsidian-vault/AI/claude/START-HERE.md` | Vault | DUP-01, 02, 06, 07, 08, 09 | none |
| P-31 | Claude help pointer | `templates/obsidian-vault/AI/claude/HELP.md` | Vault pointer | DUP-07 | none |
| P-32 | Gemini index | `templates/obsidian-vault/AI/gemini/INDEX.md` | Vault index | none | none |
| P-33 | Gemini start page | `templates/obsidian-vault/AI/gemini/START-HERE.md` | Vault | DUP-01, 02, 06, 07, 08, 09 | none |
| P-34 | Gemini help pointer | `templates/obsidian-vault/AI/gemini/HELP.md` | Vault pointer | DUP-07 | none |
| P-35 | Personal index | `templates/obsidian-vault/Personal/INDEX.md` | Vault index | none | none |
| P-36 | Daily notes index | `templates/obsidian-vault/Personal/Daily Notes/INDEX.md` | Vault index | none | none |
| P-37 | Daily note template | `templates/obsidian-vault/Personal/Templates/Daily.md` | Vault template | none | none |
| P-38 | Templates index | `templates/obsidian-vault/Personal/Templates/INDEX.md` | Vault index | none | none |
| P-39 | Professional index | `templates/obsidian-vault/Professional/INDEX.md` | Vault index | none | none |
| P-40 | Study index | `templates/obsidian-vault/Professional/Study/INDEX.md` | Vault index | DUP-08 | none |

### Public repo, non-config files (16, listed for completeness)

`README.md`, `CHANGELOG.md`, `release-please-config.json`, `.release-please-manifest.json`, `.gitignore`, `.gitattributes`, `.github/workflows/ci.yml`, `.github/workflows/release.yml`, `catalog/mcps/README.md`, `catalog/rules/README.md`, `catalog/sidecars/README.md`, `scripts/check-version-cap.py`, `tests/test_agent_packages.py`, `tests/test_version_cap.py`, `tests/apply.sh`, `tests/apply.ps1`.

Note: the `catalog/*/README.md` files and `README.md` repeat install commands. See DUP-14.

### Private overlay (6 config items)

| ID | Item | Path | Kind | Dup | Conflict |
| --- | --- | --- | --- | --- | --- |
| PR-01 | Private sidecar 1 (scheduled, weekday) | `catalog/sidecars/` (private repo) | Sidecar | DUP-17 | none |
| PR-02 | Private sidecar 2 (scheduled, weekday) | `catalog/sidecars/` (private repo) | Sidecar | none | none |
| PR-03 | Private sidecar 3 (scheduled, weekly) | `catalog/sidecars/` (private repo) | Sidecar | none | none |
| PR-04 | Private template 1 (scheduled, monthly) | `templates/sidecars/` (private repo) | Sidecar template | DUP-17 | C-07 |
| PR-05 | Private template 2 (scheduled, several times a day) | `templates/sidecars/` (private repo) | Sidecar template | DUP-17 | C-06, C-07 |
| PR-06 | Private template 3 (scheduled, periodic) | `templates/sidecars/` (private repo) | Sidecar template | DUP-17 | none |

The names, purposes, and file paths of PR-01 to PR-06 stay in the private overlay and the owner's private report. They are left out of this public file on purpose.

### Private overlay, non-config files (6)

`README.md`, `.gitignore`, `.gitattributes`, `.github/workflows/ci.yml`, `scripts/apply-templates.py`, `tests/test_private_catalog.py`.

### Legacy Fleet content (6 items, from the fresh clone)

| ID | Item | Path | Kind | Dup | Conflict |
| --- | --- | --- | --- | --- | --- |
| FL-01 | Agent catalog | `agents/manifest.toml` | Agent paths and formats | DUP-20, 21 | C-11, C-12, C-13 |
| FL-02 | Agent guide | `docs/AGENTS.md` | Agent config guide | DUP-19, 20, 21 | C-11, C-12, C-15 |
| FL-03 | Content contract (agents table, example) | `docs/CONTENT-CONTRACT.md` | Spec and example | DUP-19, 21 | C-13 |
| FL-04 | Agent module design record | `docs/AGENT-MODULE.md` | Design and examples | DUP-19, 20, 21 | C-15 |
| FL-05 | Fleet repo agent rules (for coding agents building Fleet) | `AGENTS.md` | Repo-internal rules, not user config | none | none |
| FL-06 | Agent enrollment fixtures (4 files: `tests/fixtures/agents.txt`, `tests/fixtures/views/agents.txt`, `agents import.txt`, `agents review.txt`) | `tests/fixtures/` | Test fixtures | none | C-19 |

FL-05 is repo-internal. It tells coding agents how to write Fleet's docs and prompts. It is not user agent config, so it sits outside the duplicate and conflict counts.

## Duplicate groups

Each group lists the copies and the recommendation. Recommendations only.

### DUP-01 Plain writing, no em dashes
- Copies: P-01, P-02, P-03, P-05, P-06, P-10, P-30, P-33, and the prompt of private sidecar PR-02.
- Why it matters: the rule text differs. P-01 bans em dashes only. P-10 bans em and en dashes. P-06 allows a spaced hyphen as a dash. See C-10.
- Recommendation: keep one full text in P-01. Make P-10 a pointer to it or retire it (see DUP-04 and C-09). Keep the vault start pages (P-30, P-33) as one line that points to P-01. Keep the sidecar prompts as is, since they run without the rule file.

### DUP-02 Secrets handling
- Copies: P-01 (Safety), P-02, P-03, P-11, P-17 (rule 5), P-30 (rule 3), P-33 (rule 3), private `README.md`.
- Recommendation: keep the full text in P-11 (rules catalog) or P-01, not both. Adapters and vault start pages point to it. The hygiene tests already check this text, so one source makes the test simpler too.

### DUP-03 Ask first and safety invariants
- Copies: P-01 (Safety), P-02, P-03 (Critical invariants), P-17 ("Stop and ask first"), P-05 ("decide before the call" list).
- Recommendation: P-01 is the only full list. Adapters keep only the three-line invariant block the tests require (see C-01).

### DUP-04 Git rules
- Copies: P-01 (Environment: Git bullet), P-09 (git-safety).
- Recommendation: merge into P-09 and make P-01 point to it, or fold P-09 into P-01. The rule "never push to main" is only in P-09. Keep it. Choose one home.

### DUP-05 Security hygiene
- Copies: P-01 (Safety, "Never skip auth, validation, or sanitization"), P-11.
- Recommendation: keep P-11 as the single home for the security rules, with P-01 pointing to it. Or move P-11 into P-01 and retire the catalog item. Owner decision (D3).

### DUP-06 Vault rules (Personal vs AI, one writer, read order)
- Copies: P-01 (Obsidian section), P-02, P-03, P-17 (Personal vs AI table, rules), P-30, P-33.
- Recommendation: the vault template (P-17) is the vault's own rule file. P-01 should keep only the read-first pointer. Adapters should keep only their own write folder line.

### DUP-07 Help menu and "never edit a pointer alone"
- Copies: P-01, P-02, P-03, P-17 (rule 6), P-30 (rule 5), P-33 (rule 5), P-25 (No drift rule), P-31, P-34 (pointers).
- Recommendation: P-25 is the registry. Keep the drift rule there only. Other copies keep one line that points to P-25.

### DUP-08 Professional/Study append-only
- Copies: P-01, P-02, P-03, P-17, P-30, P-33, P-40.
- Recommendation: keep the rule in P-17 (the vault's own file) and P-40 (the folder's own note). Adapters and P-01 point to it.

### DUP-09 Run vault checker after writing
- Copies: P-01, P-02, P-03, P-17 (rule 4), P-24, P-25 (drift rule 4), P-30 (rule 4), P-33 (rule 4), P-23.
- Recommendation: one line in P-17. The other copies point to it.

### DUP-10 `AI/shared/` is read-only for agents
- Copies: P-01, P-17 (map), P-27.
- Recommendation: keep P-27 as the folder note and P-17 as the rule. P-01 drops its copy.

### DUP-11 Uppercase metadata file names
- Copies: P-01, P-17.
- Recommendation: keep in P-17 only.

### DUP-12 Adapter pair (P-02 and P-03)
- Copies: the two adapters share the same header line, the same three invariants, and the same "read ~/.agents/AGENTS.md first" line.
- Recommendation: generate both adapters from one template, or keep the duplicate and state in P-01 that the invariant block is required in each adapter (see C-01 and D2).

### DUP-13 Machine-local files list (four different lists)
- Copies: README "Machine-local files", P-01 (Environment), P-08 (Step 3, item 2), and the seeding in `tests/apply.sh`.
- The four lists do not match. README includes `~/.gemini/antigravity/`. P-01 includes `~/.gitconfig`, `~/.ssh/*`, `~/.secrets`, and `*.local`. P-08 leaves out the Antigravity folder.
- Recommendation: one list in README. P-01 and P-08 point to it. The test seeds stay, since they test behavior.

### DUP-14 Install and stow commands (five copies)
- Copies: README (Manual install, GNU Stow, plain copy, chezmoi, Windows), `catalog/rules/README.md` (lines 23-26, the same stow command), `catalog/sidecars/README.md` (lines 17-22), P-08 (Step 3 preview commands), private `README.md`.
- Recommendation: keep the commands in README. Catalog READMEs link to it. P-08 links to it and keeps only the preview step.

### DUP-15 Hygiene patterns (public tests and private tests)
- Copies: `tests/test_agent_packages.py` (`FORBIDDEN_PATTERNS`) and private `tests/test_private_catalog.py` (`SECRET_PATTERNS`, `PORTABILITY_PATTERNS`). The regexes for user paths and dashes match. The token prefixes differ slightly (the private list adds `xox`).
- Recommendation: one shared test module, copied into both repos from one source, or a small shared package. The public test also reads an env var named `DOTFILES_FORBIDDEN_TERMS`, which is a leftover name from the dotfiles repo (C-17 covers the name only).

### DUP-16 CI pins (both repos)
- Copies: `.github/workflows/ci.yml` in both repos pin the same `actions/checkout` SHA, the same actionlint digest, and the same gitleaks digest. Both run the same unit test step.
- Recommendation: keep one pin list. Dependabot or a single reusable workflow can update both. Bump both repos together.

### DUP-17 Screen-activity grant block (four private sidecars)
- Copies: PR-01, PR-04, PR-05, PR-06 each list the same screen-activity MCP grants (three of them are identical).
- Recommendation: keep the grant list in one template and render it. Or accept the copies and add a test that all four match. Low urgency.

### DUP-18 MCP server shape (three catalog templates and one example)
- Copies: P-13, P-14, P-15 (one server each) and P-16 (two example servers).
- Recommendation: the catalog is the single registry. Keep P-16 as a schema example only, and link it from `catalog/mcps/README.md`. The example servers are fake, so they are safe to keep.

### DUP-19 Fleet agents-table definition (three copies)
- Copies: FL-03 (the table and the example), FL-04 (section 1, table layout, and the complete example), FL-02 (partial restatement).
- Recommendation: FL-03 is the reference. FL-04 is the design record and should not be edited as the reference. FL-02 links to FL-03 and keeps only what users need.

### DUP-20 Fleet agent paths (three copies)
- Copies: FL-01 (paths per agent), FL-02 ("Paths and limits" table and the pointer table), FL-04 (section 2 pointer table).
- Recommendation: FL-01 is the machine-readable source. FL-02 and FL-04 keep links only. Fleet's own docs are the owner's, so this is a suggestion to Fleet, not a change to make here.

### DUP-21 Fleet installed copy vs fresh clone (3 files differ)
- The installed manager (`~/.fleet/manager`, HEAD `94cd565`) differs from the clone (`76b3ac6`) in `docs/AGENT-MODULE.md`, `docs/CONTENT-CONTRACT.md`, and `docs/AGENTS.md`. `agents/manifest.toml` and root `AGENTS.md` are identical.
- Recommendation: refresh the installed copy with the normal Fleet update, after the owner confirms. Until then, treat the clone as current.

### DUP-22 "Cut just" writing habit
- Copies: P-06 (habits), P-05 (writing in the user's voice: "cut filler just").
- Recommendation: P-06 is the voice profile. P-05 points to it.

## Conflicts

### C-01 Adapter scope rule vs the test that enforces duplication (medium)
- P-01's header says adapters "point here and add only tool-specific scope".
- `tests/test_agent_packages.py` requires each adapter (P-02, P-03) to inline three invariants: "No em dashes", "Never read, print, or commit secrets", and "Ask first before".
- Both cannot be true. The test wins in practice, so the header is wrong.
- Recommendation: decide D2. Either keep the inline block and fix the header, or generate adapters from one template and change the test to check the generated output.

### C-02 Package manager rule vs MCP templates (low)
- P-01 says "bun over npm/node".
- P-13, P-14, and P-16 launch MCP servers with `npx`. P-15 uses `uvx`.
- Recommendation: D4. Add an explicit exception to P-01 for MCP launchers, which the servers document with `npx`. Or switch the templates to `bunx` after testing each server.

### C-03 Personal sidecar in the public catalog (medium)
- `catalog/sidecars/README.md` says personal or host-specific sidecars belong in the private overlay.
- P-12 (monthly-subscription-check) reads the owner's Gmail, and the README labels it "Generic".
- Recommendation: D1. Move P-12 to the private overlay, or rename it as a public example that does not read personal mail.

### C-04 Core rule depends on an optional personal skill (medium)
- P-01 says to read `~/.agents/skills/my-writing-style/SKILL.md` before drafting as the owner.
- P-06 is optional in the catalog. The setup skill lets users skip it. The manual install block in README includes it by default, and `tests/apply.sh` selects it.
- A user who skips P-06 gets a rule that points to a missing file.
- Recommendation: D1. Make the P-01 line conditional ("if installed"), or move P-06 to private, then fix the default lists.

### C-05 Personal material in the public repo (high, privacy)
- Public items with personal content: P-06 (a personal voice profile with habits and tools), P-05 and P-07 (the owner's job search, with paths), P-12 (Gmail), P-01 (the owner's name in two rules), P-03 (the owner's retirement status and dates).
- The repo's own docs say personal items belong in the private overlay (`catalog/sidecars/README.md`, the private README).
- Recommendation: D1 and D11. Move the personal items to the private overlay. Use a placeholder in public (`{{OWNER_NAME}}`) for names. Move each item in two steps: copy to private and verify, then remove from public with owner approval. Git history still holds the old text, so a history rewrite is a separate, owner-approved step.

### C-06 Sidecar writes vs the vault's daily-note rule (medium)
- P-17 rule 1: every session logs its work in today's daily note under Activity.
- PR-05 says it never writes to the Claude folder, any other index, or a daily note.
- Recommendation: D6. Add a written exception to P-17 for scheduled sidecars that write only to their own folder, or have PR-05 log one Activity line.

### C-07 Private sidecars read the Claude folder while Claude is retiring (high, dated)
- PR-05 reads a procedure file in the Claude vault folder for its rules.
- PR-04 reads the same Claude vault folder, plus a Gemini folder.
- P-03 says Claude access ends 2027-01-05, schedules are paused, and no new Claude schedules are allowed.
- Recommendation: D5. Before 2027-01-05, copy the procedure to a folder that stays (for example `AI/gemini/` or `AI/shared/`, with the owner's approval), then point both sidecars there. Or retire the two sidecars. Do not leave them reading a folder that will lose its owner.

### C-08 Claude retirement is not in the vault registry (medium)
- P-17 says the registry (P-25) is the single source of truth for each agent's scope and schedules.
- P-25 lists Claude as owning "Coding, writing, and analysis when active" with no retirement note.
- P-03 (the public adapter) holds the only retirement note.
- Recommendation: put the retirement status in the owner's private vault registry, not in the public template. The public template should stay generic. The public adapter can keep a generic line.

### C-09 Catalog rules have no consumer (medium)
- P-09, P-10, and P-11 install to `~/.agents/rules/`. No adapter, AGENTS file, vault file, or agent config reads that folder. A search of the repo finds it only in the README and tests.
- Installing them changes no agent's behavior.
- Their text duplicates P-01 (DUP-01, 04, 05).
- Recommendation: D3. Either wire one include line per agent to a combined rule file, or retire the rule catalog after the duplicates are merged into P-01.

### C-10 Dash rules differ (low)
- P-01 bans em dashes.
- P-10 bans em and en dashes.
- P-06 says the owner writes a spaced hyphen as a dash.
- The public and private tests ban em and en dashes in files.
- Recommendation: one rule text, em and en dashes banned, in P-01. P-06 should say to use a period, comma, or colon.

### C-11 Fleet writes Antigravity's `mcp_config.json` (medium)
- FL-01 (`mcp_file = .gemini/config/mcp_config.json`) and FL-02 (Antigravity row) say Fleet writes the gateway entry there.
- P-01, the README "Machine-local files" list, and P-08 say `~/.gemini/config/mcp_config.json` is machine-local and never managed.
- Recommendation: D7. Pick one owner. Recommended: Fleet owns the file, and agent-configs never writes it. Agent-configs keeps its MCP templates as reference only.

### C-12 Fleet writes `settings.json` for Claude and Gemini (medium)
- FL-01 lists `.claude/settings.json` as the Claude plugin listing file and `.gemini/settings.json` as a Gemini config path. FL-02 says Fleet writes `enabledPlugins` into `~/.claude/settings.json`.
- P-01, the README, and P-08 say `~/.claude/settings.json` and `~/.gemini/settings.json` are machine-local and never managed.
- Recommendation: D7, the same owner decision as C-11.

### C-13 Layout mismatch if Fleet consumes this repo (medium, future)
- FL-01 sets `skills_source = "agents/skills"`. This repo puts skills at `catalog/skills/<name>/.agents/skills/<name>/SKILL.md`.
- FL-03 says Fleet detects Stow packages under `packages/<package>/`. It does not name `catalog/` as a source, so Fleet would likely miss every catalog item unless `paths` is set.
- FL-03 includes root dot directories. P-08 lives at `.agents/skills/agent-configs-setup/`. If Fleet read this repo as plain content, it would install the repo's onboarding skill into the owner's home.
- Recommendation: D8. Move P-08 out of a root dot directory (for example to `docs/`), and decide the layout before any Fleet work. See the roadmap, Phase 5.

### C-14 Git identity file (low)
- FL-03 reserves `~/.config/git/local.gitconfig` for Fleet's profile identity.
- P-01 says machine-local identity lives in `~/.gitconfig`.
- Recommendation: fix the wording in P-01 once the owner picks which file holds identity. No code change.

### C-15 Fleet's Claude rule pointer (low, Fleet internal)
- FL-04 section 2 says Claude gets "one include line" in `~/.claude/CLAUDE.md`.
- FL-04 section 11 (item 7) and FL-02 say the built pointer is a link at `~/.claude/rules/fleet.md`.
- Recommendation: this is for Fleet's owner. Update the section 2 table to match the build, or mark the table as the first draft.

### C-16 README is out of date (low)
- README line 4 says "zero templates". The repo ships `templates/obsidian-vault/`.
- README line 11 calls Fleet "future". Fleet's clone is at version 0.10.0 and has the agent module built.
- Recommendation: fix both lines when the README is next edited.

### C-17 Dangling reference (low)
- `scripts/check-version-cap.py` cites `docs/spec/releases.md` (R-3) twice. That file is not in the repo.
- Recommendation: point the message at the owner's release policy, or add the file.

### C-18 Two rules pull in different directions (low)
- P-01 says "proceed only when 95%+ sure" and "ask the fewest focused questions".
- P-01 also says "implement changes directly" and "read context and search before asking".
- Recommendation: state the order in one line: search first, then ask only when a choice would be hard to undo.

### C-19 Stale Fleet test fixtures (low, Fleet internal)
- The enrollment review fixture (`tests/fixtures/views/agents review.txt`) says "Fleet 0.1.0" and uses `dotfleet update` and `dotfleet configure`.
- Fleet is at version 0.10.0 (`VERSION` in the clone), and its docs use `fleet` as the command.
- If these fixtures are golden outputs, the tests check old text. Recommendation: the Fleet owner regenerates them when the agent output changes. No change here.

## Dedupe plan, in order

1. Decide D1 to D8 (see open decisions). Nothing else should change first.
2. Move personal items (C-03, C-05) to the private overlay, one at a time, with a test in each repo that checks the item exists in exactly one place.
3. Merge DUP-01 to DUP-11 into one home each. Make the adapters and vault pages point to it.
4. Fix the tests that enforce duplication (C-01, DUP-15, DUP-16), then remove the duplicate text they require.
5. Fix the Claude dependency (C-07) before 2027-01-05.

## Open decisions

| ID | Decision | Why it matters | Recommendation |
| --- | --- | --- | --- |
| D1 | Which personal items move to the private overlay: P-05, P-06, P-07, P-12 | C-03, C-04, C-05 | Move all four. Make P-01's line conditional until they move. |
| D2 | Adapter design: inline invariants or a generated adapter | C-01, DUP-12 | Generate both adapters from one template. |
| D3 | Rules catalog: wire it in or retire it after merge | C-09, DUP-04, DUP-05 | Merge into P-01 and retire the rules catalog. |
| D4 | MCP launchers: `npx` exception or `bunx` | C-02 | Add an exception line. Test each server before any switch. |
| D5 | The two sidecars reading `AI/Claude/` | C-07. Time-sensitive: 2027-01-05 | Move the procedure to a folder that stays, or retire the sidecars. |
| D6 | Sidecar exception to the daily-note rule | C-06 | Add an exception for sidecars that write only to their own folder. |
| D7 | Who owns the agent settings files Fleet writes | C-11, C-12 | Fleet owns them. agent-configs never writes them. |
| D8 | Where the onboarding skill lives, and Fleet's layout | C-13 | Move the onboarding skill out of a root dot directory. Pick the layout in Phase 5. |
| D9 | Does Fleet need a sidecar kind | Sidecars do not map to Fleet's six item kinds | Owner ruling on a schema change. Not needed now. |
| D10 | Dell facts: OS, shell, installed agents, SSH key | Needed before the Dell rollout | Owner supplies them. See roadmap Phase 6. |
| D11 | Public owner name: a placeholder or the owner's name | C-05 | Use `{{OWNER_NAME}}` in public text, as the vault template already does. |
| D12 | Which file holds git identity | C-14 | Pick one. Low priority. |

## Appendix: checks run

- `python3 -m unittest discover -s tests -v` in the public repo: 16 tests, OK.
- `python3 -m unittest discover -s tests -v` in the private overlay: 3 tests, OK.
- Dash search (em and en) in both repos: none found.
- `git ls-files` counts: public 56 files, private 12 files.
- Installed `~/.agents/AGENTS.md` and `~/.claude/CLAUDE.md` compared to the repo: identical.
- Fleet installed manager compared to the fresh clone: three docs differ, manifest and root AGENTS.md identical.

No product code, tests, or config changed. Nothing was deleted.
