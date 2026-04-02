# Repository Guidelines

## Project Structure & Module Organization
- Root script: `tailscale-setup.sh` (interactive Bash helper for Tailscale setup).
- Documentation: `README.md` and this file (`AGENTS.md`).

## Build, Test, and Development Commands
- `./tailscale-setup.sh`: Runs the interactive setup flow (requires `tailscale` installed; some steps need `sudo`).
- `bash -n tailscale-setup.sh`: Basic syntax check for the script.

## Coding Style & Naming Conventions
- Language: Bash. Prefer `set -euo pipefail` and small helper functions.
- Indentation: 2 spaces; keep lines short and prompts user-friendly.
- Script naming: kebab-case for executables (e.g., `tailscale-setup.sh`).
- Linting/formatting: No repo-pinned tools yet; optional `shellcheck` and `shfmt -i 2` are recommended.

## Testing Guidelines
- No automated test framework is configured.
- Do a manual run on Linux and confirm:
  - `tailscale status` prints peers
  - Exit node and route prompts behave as expected
  - SSH step works when enabled

## Commit & Pull Request Guidelines
- Git history uses Conventional Commits (example: `chore: add tailscale setup script`).
- Keep commits scoped and descriptive.
- PRs should include: a short description, steps to validate (commands run), and any required approvals (exit node/route).

## Security & Configuration Tips
- Avoid committing secrets; keep tokens in `.env` or your shell environment.
- Exit nodes and subnet routes may require approval in the Tailscale admin console.
