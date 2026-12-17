# Selectable Rules Catalog

Add reusable, opt-in rule packages here as plain home-relative directories so users
can install individual rules with GNU Stow, `rsync`, `robocopy`, `chezmoi`, or Fleet:

```text
catalog/rules/<rule-name>/
  .agents/
    rules/
      <rule-name>.md
```

Example install with GNU Stow:

```bash
stow --no-folding -d ~/workspace/agent-configs/catalog/rules -t "$HOME" <rule-name>
```
