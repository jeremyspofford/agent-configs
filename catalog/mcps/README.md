# Selectable MCP Templates Catalog

MCP configuration files (`~/.gemini/config/mcp_config.json`, `~/.gemini/settings.json`)
often hold machine-local paths or API keys and are actively edited by local tools, so
never commit real credentials or host-specific binaries here.

Each folder below provides a secret-free `mcp.json` reference snippet you (or an onboarding
agent) can merge into machine-local `~/.gemini/config/mcp_config.json` without overwriting
existing servers or keys. See
[docs/examples/mcp_config.example.json](../../docs/examples/mcp_config.example.json) for
the full schema.

## Available templates

| Template | Server name | Runtime requirement | Purpose |
|---|---|---|---|
| `context7` | `context7` | `npx` (`@upstash/context7-mcp`) | Up-to-date library and framework documentation lookup |
| `playwright` | `playwright` | `npx` (`@playwright/mcp@latest`) | Browser automation and live DOM inspection |
| `fetch` | `fetch` | `uvx` (`mcp-server-fetch`) | Fetch and convert web pages to Markdown |
