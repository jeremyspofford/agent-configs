# Security Hygiene Rules

- Never read, print, log, or commit secrets, `.env` files, API keys, tokens, or credentials.
- Validate and sanitize untrusted inputs at system boundaries. Never skip authentication or authorization checks.
- Pin third-party CI actions and container images by immutable SHA digest rather than floating tags.
- Flag security concerns plainly before implementing workarounds.
