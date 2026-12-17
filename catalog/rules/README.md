# Selectable Rules Catalog

Add reusable, opt-in rule packages here as plain home-relative directories so users
can install individual rules with GNU Stow, `rsync`, `robocopy`, `chezmoi`, or Fleet:

```text
catalog/rules/<rule-name>/
  .agents/
    rules/
      <rule-name>.md
```

## Available rules

| Rule | Focus | Target path |
|---|---|---|
| `git-safety` | Fast-forward pulls, PR-only `main`, staged diff checks, conventional commits | `~/.agents/rules/git-safety.md` |
| `plain-writing` | Plain prose, zero em/en dashes, answer first, concise output | `~/.agents/rules/plain-writing.md` |
| `security-hygiene` | No secret reading/logging, boundary validation, pinned CI digests | `~/.agents/rules/security-hygiene.md` |

## Install or remove rules (GNU Stow)

```bash
stow --no-folding -v -d ~/workspace/agent-configs/catalog/rules -t "$HOME" git-safety plain-writing security-hygiene
stow -D -v -d ~/workspace/agent-configs/catalog/rules -t "$HOME" git-safety
```
