# Selectable Sidecars Catalog

Every folder under `catalog/sidecars/` is a self-contained Antigravity scheduled
sidecar package (`~/.gemini/config/sidecars/<name>/sidecar.json`). New sidecars start
disabled on a machine until you enable them in the Antigravity Automations Dashboard.

## Available sidecars

| Sidecar | Scope | Schedule (`America/New_York`) | Customize before enabling |
|---|---|---|---|
| `monthly-subscription-check` | Generic | 1st of month at 8:23 AM | Timezone (`CRON_TZ`) if outside `America/New_York`; requires the Gmail plugin/skill |
| `portfolio-pr-check` | Personal example | Weekdays at 8:30 AM | Replace `jeremyspofford/portfolio` with your own GitHub repo and adjust `CRON_TZ` |
| `weekly-content-ideas` | Personal example | Mondays at 8:54 AM | Replace `Doodlez & Swag` and topic with your own brand/topic and adjust `CRON_TZ` |

## Install or remove a single sidecar (GNU Stow)

```bash
stow --no-folding -v -d ~/workspace/agent-configs/catalog/sidecars -t "$HOME" portfolio-pr-check
stow -D -v -d ~/workspace/agent-configs/catalog/sidecars -t "$HOME" portfolio-pr-check
```
