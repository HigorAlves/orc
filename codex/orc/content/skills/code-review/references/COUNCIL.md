# Council and compliance reviewers

_Read from orc-code-review/P3. The path table, the `--council` set and the compliance dispatch._

## Path rules

Match each changed file path against the table. A match dispatches that reviewer. Match on the path, not the diff content.

| Reviewer | Paths |
|---|---|
| `orc-migration-reviewer` | `**/migrations/**`, `**/migrate/**` (`db/migrate`), `prisma/migrations/**`, `alembic/versions/**`, `**/*.sql`, `**/schema.prisma`, `db/schema.rb`, `db/structure.sql` |
| `orc-iac-reviewer` | `**/*.tf`, `**/*.tfvars`, `**/*.hcl`, `**/*.bicep`, `**/k8s/**`, `**/kubernetes/**`, `**/helm/**`, `**/charts/**`, `**/Chart.yaml`, `**/kustomization.y*ml`, `**/cloudformation/**`, `**/Dockerfile*`, `**/*.dockerfile`, `**/docker-compose*.y*ml`, `**/compose*.y*ml`, `.github/workflows/**`, `.gitlab-ci.yml` |
| `orc-supply-chain-reviewer` | `**/package.json`, `**/package-lock.json`, `**/npm-shrinkwrap.json`, `**/pnpm-lock.yaml`, `**/pnpm-workspace.yaml`, `**/yarn.lock`, `**/bun.lock*`, `**/.npmrc`, `**/go.mod`, `**/go.sum`, `**/Cargo.toml`, `**/Cargo.lock`, `**/requirements*.txt`, `**/pyproject.toml`, `**/poetry.lock`, `**/uv.lock`, `**/Pipfile*`, `**/setup.py`, `**/setup.cfg`, `**/Gemfile*`, `**/*.gemspec`, `**/composer.json`, `**/composer.lock`, `**/pom.xml`, `**/build.gradle*`, `**/gradle.lockfile`, `**/Package.swift`, `**/Package.resolved`, `**/Podfile*`, `**/*.csproj`, `**/packages.lock.json`, `**/mix.exs`, `**/mix.lock` |
| `orc-privacy-reviewer` | a path segment or file stem equal to `log`, `logs`, `logger`, `logging`, `analytics`, `telemetry`, `tracking`. Also a file stem equal to `user`, `users`, `profile`, `account`, `customer` (any extension) under `models/`, `entities/`, `schemas/` or `domain/` |

NOTE: privacy matching is conservative on purpose. A file stem is the file name up to its first dot: `logger.ts` and `user.model.ts` match, `catalog.ts` does not. Add `--council` to force every council reviewer.

## `--council`

`--council` dispatches all six council reviewers, matched or not:

- `orc-migration-reviewer`, `orc-iac-reviewer`, `orc-supply-chain-reviewer`, `orc-privacy-reviewer`.
- `orc-patterns-reviewer` — the change against the repo's documented rules. Dispatched only by `--council`.
- `orc-second-opinion` — a cold review of the whole diff. Dispatched only by `--council`.

## Briefs

Give each council reviewer the same inputs as `orc-pr-reviewer`, minus the spec. Exceptions:

- `orc-second-opinion` gets the spec, and never another reviewer's findings or summary.
- `orc-supply-chain-reviewer` gets the licence policy path, when the repo has one.

## Compliance

1. Fetch `docs/agents/compliance.md` from the PR's base branch.
2. If the fetch fails with 404, skip the compliance review silently.
3. Parse one regime per bullet, per `orc-compliance-review` Declare a regime.
4. Dispatch one `orc-compliance-reviewer` per regime, in the same response as the others.
5. Give each the regime name, the PR ref, the diff path and that bullet's notes.

```bash
gh api -H 'Accept: application/vnd.github.raw' \
  "repos/<owner>/<repo>/contents/docs/agents/compliance.md?ref=<baseRefName>"
```

NOTE: step 1 reads the base branch on purpose. A PR cannot remove its own compliance review. In multi-PR mode, read each PR's repo.
