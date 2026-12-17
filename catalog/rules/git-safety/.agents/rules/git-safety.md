# Git Safety Rules

- Pull with fast-forward only (`git pull --ff-only`) so local branches never accrue silent merge commits.
- Never push directly to `main` and never force-push shared branches. Use feature branches and pull requests.
- Inspect `git status` and `git diff --staged` before every commit. Never stage `.env` files, keys, credentials, or unintended files.
- Use conventional commit prefixes (`feat:`, `fix:`, `docs:`, `refactor:`, `chore:`).
