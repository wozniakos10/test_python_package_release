# test-python-package-release

Template repository demonstrating a complete CI/CD pipeline for Python packages
published to PyPI.

**Documentation:** https://wozniakos10.github.io/test_python_package_release/

> **Starting a new project from this template?** Go to
> [Using this template](#using-this-template).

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
├── scripts/             # init-template.sh: turn the template into your package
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
(`main-protection`, see [Configure GitHub and services](#3-configure-github-and-services))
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

## Using this template

### 1. Create your repository

On GitHub, click **Use this template** → **Create a new repository**, then
clone it. (The button appears once the template repo has Settings → General →
**Template repository** enabled. Without it, clone this repo and push it to a
new one.)

### 2. Run the init script

From the repository root, on a clean working tree:

```bash
scripts/init-template.sh
```

It asks for the PyPI package name (kebab-case, e.g. `my-lib`), a one-line
description, author name and email, and the GitHub `owner/repo` (defaults come
from `git config` and the `origin` remote). All values can also be passed as
flags, see `scripts/init-template.sh --help`. It then:

- renames the package everywhere: `src/<module>/`, imports, `pyproject.toml`
  (name, hatch packages, `--cov` target), `zensical.toml` (API Reference
  modules), release-please config, workflows (Docker image name, wheel smoke
  test), `Dockerfile` and the docs
- points every GitHub, docs and PyPI link at your repository, and sets the
  author in `pyproject.toml` and `LICENSE`
- removes the example modules (`calculator`, `strings`), their tests and the
  template's design notes (`docs/superpowers/`), and adds a minimal `core.py`
  with a `greet()` function, a doctest and a unit test
- resets the version to `0.0.0` (release-please makes your first release),
  empties `CHANGELOG.md` and regenerates `uv.lock`

The changes are staged, not committed. Check and commit them:

```bash
git status && git diff --cached
uv sync --group dev && uv run pytest
git commit -m "chore: initialize from template"
```

The script refuses to run twice or on uncommitted changes. You can delete it
afterwards.

### 3. Configure GitHub and services

These settings live outside the code, so the script cannot make them. Below,
`<package-name>` is the PyPI name you chose (the script already rewrote the
examples in this section).

1. **Workflow permissions**: Settings → Actions → General → Workflow
   permissions. Enable:
   - "Read and write permissions"
   - "Allow GitHub Actions to create and approve pull requests"

2. **Personal Access Token for release-please**: create a fine-grained PAT
   ([generate here](https://github.com/settings/personal-access-tokens/new))
   scoped to this repo with `Contents: read+write`, `Pull requests: read+write`,
   `Workflows: read+write`. Add it as repository secret `RELEASE_PLEASE_TOKEN`.
   Events from the default `GITHUB_TOKEN` do not trigger other workflows, so
   without it the release would not start `publish.yml`, `docker-publish.yml`
   or `docs.yml`.

3. **Trusted Publishers** on [PyPI](https://docs.pypi.org/trusted-publishers/)
   and [TestPyPI](https://test.pypi.org/manage/account/publishing/). Use a
   "pending publisher" while the project does not exist yet. Point each to:
   - Repository: your `owner/repo`
   - Workflow name: `publish.yml`
   - Environment name: `pypi` and `testpypi` respectively

   If you rename the GitHub repository later, update both entries, or
   publishing fails.

4. **Environments** `testpypi` and `pypi` under Settings → Environments. For
   each, under **Deployment branches and tags**:
   - Select "Selected branches and tags"
   - Add a **branch** rule: `main`
   - Add a **tag** rule (toggle ref type to "Tag" in the modal) with the tag
     pattern release-please produces: `<package-name>-v*`
     (e.g. `test-python-package-release-v*`)

   Optional production gate: add yourself as a **Required reviewer** on `pypi`
   (free on public repositories), so every PyPI release waits for approval.

5. **Docker Hub**: Settings → Secrets and variables → Actions:
   - Variable `DOCKERHUB_USERNAME`: your Docker Hub username
   - Secret `DOCKERHUB_TOKEN`: a
     [personal access token](https://app.docker.com/settings/personal-access-tokens)
     with Read & Write scope

6. **GitHub Pages**: Settings → Pages → Source: **GitHub Actions**. Then in
   Settings → Environments → `github-pages` (created automatically) add a
   **tag** deployment rule `test-python-package-release-v*` next to `main`: the
   deploy job runs on the release tag, which is rejected otherwise.

7. **Branch protection ruleset** for `main`: Settings → Rules → Rulesets →
   New branch ruleset:
   - **Enforcement status**: Active (a Disabled ruleset enforces nothing)
   - **Target branches**: Include default branch (`main`)
   - **Restrict deletions** and **Block force pushes**
   - **Require a pull request before merging** (required approvals can stay
     at 0 for a solo project)
   - **Require status checks to pass**, then Add checks: `lint`,
     `test (3.11)`, `test (3.12)`, `test (3.13)`, `test (3.14)`, `commitlint`,
     `docs`, `build-package`, `build-docker`. A check appears in the search
     only after it has run once, so open a first PR before this step.
   - Release PRs from release-please run the same checks, so they merge like
     any other PR.

8. **(Optional) Claude review**: install the
   [Claude GitHub App](https://github.com/apps/claude) on the repository and
   add an `ANTHROPIC_API_KEY` secret. Comment `@claude` on a PR to get a
   review. Without it, `claude-review.yml` simply does nothing.
