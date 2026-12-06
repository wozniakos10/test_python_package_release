# test-python-package-release

Template repository demonstrating a complete CI/CD pipeline for Python packages
published to PyPI.

**Documentation:** https://wozniakos10.github.io/test_python_package_release/

## Quick start

```bash
uv sync --group dev
uv run pytest
```

## Project layout

```
.
├── .github/workflows/   # CI, Claude review, release-please, publish, docker, docs
├── src/                 # library code (src/ layout)
├── tests/               # pytest tests
├── docs/                # documentation pages (Markdown)
├── zensical.toml        # documentation site config
├── Dockerfile
├── pyproject.toml       # single source of truth: build, deps, ruff, pytest, tox
├── .pre-commit-config.yaml
├── commitlint.config.cjs
└── CHANGELOG.md         # managed by release-please
```

## Development tooling

The template ships with an opinionated, modern Python toolchain — all
configured in `pyproject.toml` (no scattered config files).

| Tool | Purpose | Where it runs |
|---|---|---|
| [**uv**](https://docs.astral.sh/uv/) | Package manager, virtualenv handler, Python installer, build tool. Replaces `pip` + `venv` + `pip-tools` + `pyenv`. | Local + CI |
| [**ruff**](https://docs.astral.sh/ruff/) | Linter + formatter (replaces flake8, isort, black, pyupgrade). Also enforces Google-style docstrings on public code (`D` rules). | pre-commit + CI lint job |
| [**ty**](https://github.com/astral-sh/ty) | Static type checker by Astral (faster mypy alternative). | CI lint job + `tox -e type` |
| [**pytest**](https://docs.pytest.org/) | Test runner; also runs the `>>>` examples in docstrings as doctests (`--doctest-modules`). | Local + CI test matrix |
| [**pytest-cov**](https://pytest-cov.readthedocs.io/) | Coverage reporting via `coverage.py`; enforces a minimum of 70% (`--cov-fail-under=70`). | Every `pytest` run (local + CI) |
| [**tox**](https://tox.wiki/) + [**tox-uv**](https://github.com/tox-dev/tox-uv) | Isolated test environments per Python version (3.11 to 3.14) backed by uv for speed. | Local + CI test matrix |
| [**pre-commit**](https://pre-commit.com/) | Git hook framework — runs ruff and conventional-commit checks before every commit. | Local |
| [**conventional-pre-commit**](https://github.com/compilerla/conventional-pre-commit) | Pure-Python validator for [Conventional Commits](https://www.conventionalcommits.org/) commit messages. | pre-commit (commit-msg stage) |
| [**commitlint**](https://commitlint.js.org/) | Node-based validator that re-checks every commit on a PR. | CI `commitlint` job |
| [**Zensical**](https://zensical.org/) + [**mkdocstrings**](https://mkdocstrings.github.io/python/) | Documentation site; the API Reference is generated from docstrings. | CI `docs` job, GitHub Pages on release |
| [**hatchling**](https://hatch.pypa.io/) | PEP 517 build backend used by `uv build` to produce wheel/sdist. | Build / publish |
| [**release-please**](https://github.com/googleapis/release-please) | Parses Conventional Commits → bumps version → updates CHANGELOG → tags releases. | CI on push to `main` |
| [**claude-code-action**](https://github.com/anthropics/claude-code-action) | Claude reviews PRs on demand when you comment `@claude`. | CI on PR comment |
| [**Dependabot**](https://docs.github.com/en/code-security/dependabot) | Weekly grouped PRs updating GitHub Actions and uv dev-dependencies. | GitHub native |

## Development commands

```bash
# Install all dev deps + create .venv
uv sync --group dev

# Install hooks (runs ruff and conventional commit-msg validation)
uv run pre-commit install --hook-type pre-commit --hook-type commit-msg

# Full test matrix (3.11 to 3.14) — tox spawns isolated uv envs per version
uv run tox

# Single env (fastest iteration)
uv run tox -e py313 -- -k calculator   # only tests matching "calculator"

# Lint / format / type check (one-off, without tox)
uv run ruff check .
uv run ruff format --check .
uv run ty check src

# Build the distribution locally
uv build

# Documentation: live preview on http://localhost:8000, or strict build into site/
uv run --group docs zensical serve
uv run --group docs zensical build

# Add a new dependency (auto-updates uv.lock — commit both files)
uv add httpx
uv add --group dev pytest-mock
```

## Commits

Every commit MUST follow the
[Conventional Commits](https://www.conventionalcommits.org/) specification.

Examples:
- `feat: add support for negative numbers`
- `fix(calculator): correct divide by zero error`
- `chore(deps): bump ruff to 0.9`
- `feat!: drop Python 3.10 support` (breaking change → major bump)

Enforced locally by `conventional-pre-commit` (commit-msg hook) and in CI by
`commitlint`.

## Quality gates

Nothing lands on `main` without passing CI. A GitHub ruleset
(`main-protection`, see [setup step 7](#first-time-setup-after-cloning-the-template))
requires a PR and these status checks to be green before merging:

| Check | What it enforces |
|---|---|
| `lint` | `ruff check` (including docstring rules), `ruff format --check`, `ty check src` |
| `test (3.11)`, `test (3.12)`, `test (3.13)`, `test (3.14)` | Unit tests and doctests pass **and** total coverage is at least 70% |
| `commitlint` | Every commit in the PR follows Conventional Commits |
| `docs` | The documentation site builds in strict mode |
| `build-package` | `uv build` succeeds, `twine check --strict` passes and the wheel imports |
| `build-docker` | The Docker image builds and runs |

### Test coverage

Coverage (lines and branches) is measured on every `pytest` run: the flags
live in `[tool.pytest.ini_options].addopts` in `pyproject.toml`, and branch
coverage is enabled in `[tool.coverage.run]`. If total coverage
drops below 70%, pytest exits with an error even when all tests pass, which
fails the `test` jobs and blocks the merge.

```bash
uv run pytest                        # tests + coverage table with missing lines
uv run pytest --cov-report=html      # HTML report, then: open htmlcov/index.html
uv run pytest --no-cov               # quick run without coverage
```

To change the threshold, edit `--cov-fail-under` in `pyproject.toml`.

## Documentation

The site at https://wozniakos10.github.io/test_python_package_release/ is
built with [Zensical](https://zensical.org/) from two sources:

- **Hand-written pages** in `docs/` (Markdown), listed in `nav` in
  `zensical.toml`. `docs/superpowers/` holds internal design notes and is
  excluded from the site.
- **API Reference**, generated automatically: the `api-autonav` plugin creates
  one page per module in `src/test_python_package_release/`, and
  `mkdocstrings` renders each function's signature, type hints and
  Google-style docstring. A new module or function shows up in the docs
  without touching any docs file.

Every public module and function needs a docstring (ruff `D` rules, Google
convention). Examples written as `>>>` doctests are executed by pytest, so
they cannot drift from the code:

```python
def divide(a: float, b: float) -> float:
    """Divide one number by another.

    Args:
        a: Dividend.
        b: Divisor.

    Returns:
        The quotient of ``a`` and ``b``.

    Raises:
        ZeroDivisionError: If ``b`` is zero.

    Examples:
        >>> divide(6, 3)
        2.0
    """
```

`docs.yml` builds the site in strict mode on every PR (the `docs` check) and
deploys it to GitHub Pages when a release is published (or on manual run).

## Release flow

```
PR opened ──▶ ci.yml (lint, ty, pytest + doctests matrix, commitlint,
                     package build, docker build)
         ──▶ docs.yml (strict docs build)
                │
                └─ optional: comment "@claude" ──▶ claude-review.yml

PR merged ──▶ main ──▶ release-please.yml
                          │
                          └─ creates/updates a "Release PR"
                             (bumps version, regenerates CHANGELOG)

Release PR merged ──▶ release-please tags + creates GitHub Release
                          │
                          ├─ publish.yml ──▶ uv build
                          │                 ──▶ TestPyPI (OIDC)
                          │                 ──▶ PyPI (OIDC, gated env)
                          │
                          ├─ docker-publish.yml ──▶ Docker Hub
                          │                        (<version>, <major.minor>, sha-*)
                          │
                          └─ docs.yml ──▶ GitHub Pages
```

## Docker image

Each GitHub Release also publishes a multi-arch image (amd64, arm64) to
Docker Hub. To try it locally:

```bash
docker build -t test-python-package-release .
docker run --rm test-python-package-release
```

Required repo configuration (Settings → Secrets and variables → Actions):

- Variable `DOCKERHUB_USERNAME`: your Docker Hub username
- Secret `DOCKERHUB_TOKEN`: a Docker Hub
  [personal access token](https://app.docker.com/settings/personal-access-tokens)
  with Read & Write scope

## First-time setup after cloning the template

1. **Rename the package**: update `name` in `pyproject.toml`, the directory
   under `src/`, and imports in `tests/`. Also update the `package-name` and
   `extra-files` paths in `.github/release-please-config.json`.

2. **Workflow permissions**: Settings → Actions → General → Workflow
   permissions. Enable:
   - "Read and write permissions"
   - "Allow GitHub Actions to create and approve pull requests"

3. **Personal Access Token for release-please**: create a fine-grained PAT
   ([generate here](https://github.com/settings/personal-access-tokens/new))
   scoped to this repo with `Contents: read+write`, `Pull requests: read+write`,
   `Workflows: read+write`. Add as repository secret `RELEASE_PLEASE_TOKEN`.
   (Required so the GitHub Release created by release-please triggers the
   `publish.yml` workflow — events from the default `GITHUB_TOKEN` do not
   trigger other workflows.)

4. **Install the Claude Code GitHub App** at
   [github.com/apps/claude](https://github.com/apps/claude) and grant access to
   this repo. Add `ANTHROPIC_API_KEY` repository secret.

5. **Configure Trusted Publishers** on
   [PyPI](https://docs.pypi.org/trusted-publishers/) and
   [TestPyPI](https://docs.pypi.org/trusted-publishers/) for your repo. Use
   "pending publisher" if the project doesn't exist yet. Point each to:
   - Workflow name: `publish.yml`
   - Environment name: `pypi` (production) and `testpypi` respectively

6. **Create GitHub Environments** `testpypi` and `pypi` under Settings →
   Environments. For each, under **Deployment branches and tags**:
   - Select "Selected branches and tags"
   - Add a **branch** rule: `main`
   - Add a **tag** rule (toggle ref type to "Tag" in the modal): use the tag
     pattern that release-please produces — by default
     `<package-name>-v*` (e.g. `test-python-package-release-v*`)

7. **Branch protection ruleset** for `main`: Settings → Rules → Rulesets →
   New branch ruleset (this repo uses one named `main-protection`):
   - **Enforcement status**: Active (a Disabled ruleset enforces nothing)
   - **Target branches**: Include default branch (`main`)
   - **Restrict deletions** and **Block force pushes**
   - **Require a pull request before merging** (required approvals can stay
     at 0 for a solo project)
   - **Require status checks to pass**, then Add checks: `lint`,
     `test (3.11)`, `test (3.12)`, `test (3.13)`, `test (3.14)`, `commitlint`, `docs`,
     `build-package`, `build-docker`.
     A check appears in the search only after it has run at least once in
     the repo. "Require branches to be up to date" is optional and stricter.
   - Release PRs from release-please run the same checks (they are created
     with `RELEASE_PLEASE_TOKEN`), so they merge like any other PR. Add
     yourself to the bypass list only if you need an emergency override.

8. **GitHub Pages**: Settings → Pages → Source: **GitHub Actions**. Then in
   Settings → Environments → `github-pages` (created automatically) add a
   **tag** deployment rule `test-python-package-release-v*` next to `main`:
   the deploy job runs on the release tag, which is rejected otherwise.

9. **(Optional) Production gate** for PyPI publishing — on Pro/Team/Enterprise
   plans only: add a Required reviewer on the `pypi` environment to require
   manual approval before production publish.
