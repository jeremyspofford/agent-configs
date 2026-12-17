# Selectable Sidecars Catalog

Every folder under `catalog/sidecars/` is a self-contained, generic Antigravity
scheduled sidecar package (`~/.gemini/config/sidecars/<name>/sidecar.json`). New
sidecars start disabled on a machine until you enable them in the Antigravity
Automations Dashboard.

Personal or host-specific sidecars belong in a separate private overlay repo (for
example `jeremyspofford/agent-configs-private`).

## Available sidecars

| Sidecar | Scope | Schedule (`America/New_York`) | Customize before enabling |
|---|---|---|---|
| `monthly-subscription-check` | Generic | 1st of month at 8:23 AM | Timezone (`CRON_TZ`) if outside `America/New_York`; requires the Gmail plugin/skill |

## Install or remove a single sidecar (GNU Stow)

```bash
stow --no-folding -v -d ~/workspace/agent-configs/catalog/sidecars -t "$HOME" monthly-subscription-check
stow -D -v -d ~/workspace/agent-configs/catalog/sidecars -t "$HOME" monthly-subscription-check
```
