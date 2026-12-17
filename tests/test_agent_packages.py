"""Validate core packages, selectable catalog items, onboarding skill, and Obsidian vault template."""

import json
import os
import pathlib
import re
import subprocess
import sys
import unittest

REPO_ROOT = pathlib.Path(__file__).resolve().parent.parent
CORE_PACKAGES = [
    REPO_ROOT / "packages" / "agents",
    REPO_ROOT / "packages" / "agents-gemini",
    REPO_ROOT / "packages" / "agents-claude",
]
CATALOG_ROOT = REPO_ROOT / "catalog"
FORBIDDEN_PATTERNS = [
    ("hardcoded macOS user path", re.compile(r"/Users/[^/\s\"']+")),
    ("hardcoded Linux user path", re.compile(r"/home/[^/\s\"']+")),
    ("hardcoded Windows user path", re.compile(r"[A-Za-z]:\\Users\\[^\\\s\"']+")),
    ("hardcoded macOS app binary", re.compile(r"/Applications/[^\s\"']+")),
    ("macOS-only osascript", re.compile(r"\bosascript\b", re.IGNORECASE)),
    ("local Screenpipe API key", re.compile(r"\bSCREENPIPE_LOCAL_API_KEY\b")),
    ("token or secret prefix", re.compile(r"\b(ghp_|gho_|AIza|AKIA)[A-Za-z0-9_-]{8,}|BEGIN [A-Z ]*PRIVATE KEY")),
    ("email address", re.compile(r"\b(?!git@github\.com\b|git@gitlab\.com\b)[A-Za-z0-9._%+-]+@[A-Za-z0-9.-]+\.[A-Za-z]{2,}")),
    ("em dash", re.compile(r"\u2014")),
    ("en dash", re.compile(r"\u2013")),
]


def check_frontmatter(test_case: unittest.TestCase, path: pathlib.Path) -> None:
    text = path.read_text(encoding="utf-8")
    test_case.assertTrue(text.startswith("---\n"), f"{path} missing YAML frontmatter start")
    parts = text.split("---\n", 2)
    test_case.assertGreaterEqual(len(parts), 3, f"{path} missing YAML frontmatter end")
    fm = parts[1]
    test_case.assertRegex(fm, r"(?m)^name:\s*\S+", f"{path} missing frontmatter name")
    test_case.assertRegex(fm, r"(?m)^description:\s*\S+", f"{path} missing frontmatter description")


class AgentConfigsTest(unittest.TestCase):
    def test_canonical_and_adapter_pointers(self):
        canonical = REPO_ROOT / "packages" / "agents" / ".agents" / "AGENTS.md"
        self.assertTrue(canonical.is_file(), "canonical AGENTS.md is missing")
        # Skills live in catalog/skills/, not bundled inside packages/agents/.
        self.assertFalse(
            (REPO_ROOT / "packages" / "agents" / ".agents" / "skills").exists(),
            "skills should live individually under catalog/skills/, not bundled in packages/agents/",
        )

        for adapter in [
            REPO_ROOT / "packages" / "agents-gemini" / ".gemini" / "GEMINI.md",
            REPO_ROOT / "packages" / "agents-claude" / ".claude" / "CLAUDE.md",
        ]:
            self.assertTrue(adapter.is_file(), f"adapter missing: {adapter}")
            text = adapter.read_text(encoding="utf-8")
            self.assertIn("~/.agents/AGENTS.md", text, f"{adapter} must point to ~/.agents/AGENTS.md")
            self.assertIn("No em dashes", text, f"{adapter} must inline plain-writing invariant")
            self.assertIn("Never read, print, or commit secrets", text, f"{adapter} must inline secrets invariant")
            self.assertIn("Ask first before", text, f"{adapter} must inline ask-first invariant")

    def test_selectable_skills_and_onboarding_skill_frontmatter(self):
        skills_dir = CATALOG_ROOT / "skills"
        skill_pkgs = sorted(p for p in skills_dir.iterdir() if p.is_dir())
        self.assertGreaterEqual(len(skill_pkgs), 1, "expected at least one selectable skill package")
        for pkg in skill_pkgs:
            skill_md = pkg / ".agents" / "skills" / pkg.name / "SKILL.md"
            self.assertTrue(skill_md.is_file(), f"expected {skill_md}")
            check_frontmatter(self, skill_md)

        setup_skill = REPO_ROOT / ".agents" / "skills" / "agent-configs-setup" / "SKILL.md"
        self.assertTrue(setup_skill.is_file(), "onboarding skill missing")
        check_frontmatter(self, setup_skill)

    def test_selectable_sidecars_and_examples_valid_json(self):
        sidecars_dir = CATALOG_ROOT / "sidecars"
        sidecars_readme = sidecars_dir / "README.md"
        self.assertTrue(sidecars_readme.is_file(), "catalog/sidecars/README.md missing")
        readme_text = sidecars_readme.read_text(encoding="utf-8")
        sidecar_pkgs = sorted(p for p in sidecars_dir.iterdir() if p.is_dir())
        self.assertGreaterEqual(len(sidecar_pkgs), 1, "expected at least one selectable sidecar package")
        for pkg in sidecar_pkgs:
            self.assertIn(
                f"`{pkg.name}`",
                readme_text,
                f"catalog/sidecars/README.md must document sidecar {pkg.name}",
            )
            sc = pkg / ".gemini" / "config" / "sidecars" / pkg.name / "sidecar.json"
            self.assertTrue(sc.is_file(), f"expected {sc}")
            data = json.loads(sc.read_text(encoding="utf-8"))
            for key in ("builtin", "args", "display_name", "description"):
                self.assertIn(key, data, f"{sc} missing key {key}")
            self.assertEqual(data["builtin"], "schedule")
            self.assertIsInstance(data["args"], list)
            self.assertGreaterEqual(len(data["args"]), 4)

        mcp_example = REPO_ROOT / "docs" / "examples" / "mcp_config.example.json"
        mcp_data = json.loads(mcp_example.read_text(encoding="utf-8"))
        self.assertIn("mcpServers", mcp_data)

    def test_selectable_rules_and_mcps(self):
        rules_dir = CATALOG_ROOT / "rules"
        rules_readme = (rules_dir / "README.md").read_text(encoding="utf-8")
        rule_pkgs = sorted(p for p in rules_dir.iterdir() if p.is_dir())
        self.assertGreaterEqual(len(rule_pkgs), 1, "expected at least one selectable rule package")
        for pkg in rule_pkgs:
            self.assertIn(f"`{pkg.name}`", rules_readme, f"catalog/rules/README.md missing {pkg.name}")
            rule_md = pkg / ".agents" / "rules" / f"{pkg.name}.md"
            self.assertTrue(rule_md.is_file(), f"expected {rule_md}")
            self.assertTrue(rule_md.read_text(encoding="utf-8").strip(), f"{rule_md} is empty")

        mcps_dir = CATALOG_ROOT / "mcps"
        mcps_readme = (mcps_dir / "README.md").read_text(encoding="utf-8")
        mcp_pkgs = sorted(p for p in mcps_dir.iterdir() if p.is_dir())
        self.assertGreaterEqual(len(mcp_pkgs), 1, "expected at least one selectable MCP template")
        for pkg in mcp_pkgs:
            self.assertIn(f"`{pkg.name}`", mcps_readme, f"catalog/mcps/README.md missing {pkg.name}")
            mcp_json = pkg / "mcp.json"
            self.assertTrue(mcp_json.is_file(), f"expected {mcp_json}")
            data = json.loads(mcp_json.read_text(encoding="utf-8"))
            self.assertIn("mcpServers", data, f"{mcp_json} missing mcpServers")
            self.assertIn(pkg.name, data["mcpServers"], f"{mcp_json} missing server {pkg.name}")

    def test_obsidian_vault_template_passes_vault_check(self):
        vault_dir = REPO_ROOT / "templates" / "obsidian-vault"
        checker = vault_dir / "AI" / "Machine" / "vault_check.py"
        self.assertTrue(checker.is_file(), "vault_check.py missing from template")
        res = subprocess.run(
            [sys.executable, str(checker), str(vault_dir)],
            capture_output=True,
            text=True,
            check=False,
        )
        self.assertEqual(
            res.returncode,
            0,
            f"vault_check.py failed on template:\nSTDOUT: {res.stdout}\nSTDERR: {res.stderr}",
        )

    def test_public_repo_hygiene_and_portability(self):
        patterns = list(FORBIDDEN_PATTERNS)
        extra_terms = os.environ.get("DOTFILES_FORBIDDEN_TERMS", "")
        for term in (t.strip() for t in extra_terms.split(",") if t.strip()):
            patterns.append((f"custom forbidden term {term!r}", re.compile(re.escape(term), re.IGNORECASE)))

        files = [REPO_ROOT / "README.md", REPO_ROOT / "docs" / "examples" / "mcp_config.example.json"]
        for root in CORE_PACKAGES + [CATALOG_ROOT, REPO_ROOT / ".agents", REPO_ROOT / "templates"]:
            files.extend(p for p in root.rglob("*") if p.is_file())

        for path in sorted(set(files)):
            text = path.read_text(encoding="utf-8")
            for label, pattern in patterns:
                self.assertIsNone(
                    pattern.search(text),
                    f"{path.relative_to(REPO_ROOT)} contains {label}",
                )


if __name__ == "__main__":
    unittest.main()
