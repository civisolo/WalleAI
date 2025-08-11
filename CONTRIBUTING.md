# Contributing to WordFury

Thanks for your interest in contributing! We welcome issues, discussions, and pull requests. This document explains how to get started and how we work together.

## Code of Conduct
Please be respectful and constructive in all interactions. Harassment, discrimination, and personal attacks are not tolerated.

## Ways to Contribute
- Report bugs and suggest enhancements (open an Issue)
- Improve documentation (README, docs, comments)
- Fix bugs and add tests
- Implement new features (prefer small, focused PRs)

## Development Setup
Prerequisites:
- Node.js >= 18
- Python >= 3.9
- MongoDB (local or hosted)
- Flutter toolchain (optional, for the client)

Steps:
```bash
# 1) Fork the repo and clone your fork
git clone https://github.com/<your-account>/WordFury.git
cd WordFury

# 2) Node dependencies
npm install

# 3) Python dependencies
pip install -r requirements.txt

# 4) Environment variables
cp .env.example .env.local
# On Windows PowerShell
# Copy-Item .env.example .env.local
# Fill in required secrets (OpenAI, MongoDB, etc.)

# 5) Run services
npm run start-dev   # Node API (Unix)
# or npm run start-dev-w (Windows)
npm run start-python-dev  # Python service (port 9997)

# 6) Run tests
npm test
```

## Branching & Workflow
- Base branch: `main`
- Create feature branches from `main`: `feature/short-description`
- Keep PRs small, focused, and easy to review
- Rebase or merge `main` frequently to reduce drift

## Commit Messages
Use clear, descriptive commit messages. Conventional Commits are encouraged:
- `feat: add new chat summarization endpoint`
- `fix: handle stripe webhook signature errors`
- `docs: update deployment guide`
- `refactor: simplify DB token updates`
- `test: add unit tests for users.signup`

## Coding Guidelines
- JavaScript/TypeScript (Node):
  - Prefer clarity over cleverness
  - Use early returns and explicit error handling
  - Keep functions small and cohesive
  - Respect existing formatting and linting; run ESLint if configured
- Python:
  - Write readable, explicit code; handle edge cases
  - Keep functions pure and testable where possible
- General:
  - Avoid deep nesting; validate inputs early
  - Use meaningful names (no single-letter identifiers)
  - Do not commit secrets or private assets

## Tests
- Test runner: `jest`
- API tests: `supertest`
- Place tests under `test/`
- For new features/bug fixes:
  - Add unit/integration tests
  - Ensure `npm test` passes locally

## Documentation
- Update `README.md` and docs when behavior or setup changes
- Add comments for non-obvious logic (explain why, not what)

## Pull Requests
Before submitting a PR:
- Ensure the code compiles and tests pass
- Keep the diff focused (split large changes into separate PRs)
- Include a clear description:
  - What is changed and why
  - Breaking changes or migrations
  - Testing strategy and results

Review process:
- Maintainers will review and request changes if needed
- We may ask for additional tests or docs
- Once approved, a maintainer will squash and merge (or merge as-is)

## Security
- Never include secrets in code, logs, or screenshots
- Use environment variables as documented in `.env.example`
- If you discover a vulnerability, please report it privately (do not open a public issue). Email the maintainers or use your organization’s standard security channel.

## Release & Changelog
- Maintainers may tag releases on `main`
- Changelogs are summarized from merged PRs and commit messages (Conventional Commits help)

## Style & Tooling Checklist (Recommended)
- Lint (if configured): `npm run lint`
- Format (if configured): `npm run format`
- Tests: `npm test`
- Type checks (if configured)

Thanks for contributing to WordFury!
