# git-credential-env-sh

git-credential-env-sh

## Commands

```bash
just setup     # Install hooks and tools
just lint      # Run shellcheck
just fmt       # Format with shfmt
just check     # Run all quality checks (what CI runs)
```

## Structure

```
bin/           -- The credential helper script
.github/       -- CI/CD workflows
```

## Conventions

- Use `type(scope): description` for commit subjects and PR titles. Scope is optional.
  Allow a single breaking marker as in `feat!: remove v1` or `feat(api)!: remove v1`.
  Only the final squash subject has a 72-character limit, including ` (#N)`.
- Types: feat, fix, docs, style, refactor, perf, test, build, ci, chore, revert
- Format with shfmt before committing (`shfmt -w -i 2 -ci -bn`)
- Lint with shellcheck -- all warnings are errors
- Script must be valid POSIX sh (no bashisms)
- SonarCloud for code quality gates (never Codecov)

## Do NOT

- Commit secrets or .env files
- Skip lefthook hooks (no --no-verify)
