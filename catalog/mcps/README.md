# Selectable MCP Templates Catalog

MCP configuration files (`~/.gemini/config/mcp_config.json`, `~/.gemini/settings.json`)
often hold machine-local paths or API keys and are actively edited by local tools, so
never commit real credentials or host-specific binaries here.

Add secret-free MCP server reference snippets here (one folder per server) so users or
an onboarding agent can merge chosen servers into their machine-local MCP config. See
[docs/examples/mcp_config.example.json](../../docs/examples/mcp_config.example.json) for
the expected JSON shape.
