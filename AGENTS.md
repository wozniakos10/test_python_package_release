# AGENTS.md

<!-- template-only -->
Python library **template**: the example package (`calculator`, `strings`) exists
to exercise the CI/CD pipeline.
<!-- /template-only -->
Configuration lives in `pyproject.toml`, `zensical.toml` and `.github/`; read
them instead of guessing.

## Commands

- `uv` only (`uv add`, `uv run ...`); never `pip install`.
- `uv run pytest`: unit tests, doctests from `src/` and the coverage gate (70%,
  lines and branches) in one run. A green test suite still fails below 70%.
- `uv run tox`: the CI matrix (Python 3.11 to 3.14, lint, type).
- `uv run ruff check . && uv run ruff format --check . && uv run ty check src`:
  the `lint` job. The type checker is `ty`, not mypy.
- `uv run --group docs zensical build`: docs in strict mode, the `docs` job.

## Commits and releases

- Every commit follows Conventional Commits (pre-commit hook locally,
  commitlint in CI). `feat` bumps minor, `fix` bumps patch, `!` bumps major:
  choose the type for the version it produces.
- release-please owns the version: `pyproject.toml` `version`, `__version__`
  in `__init__.py`, `.github/.release-please-manifest.json` and `CHANGELOG.md`
  change only through its Release PR.
- A published GitHub Release triggers `publish.yml` (TestPyPI, then PyPI after
  manual approval), `docker-publish.yml` and `docs.yml`. Release tags look like
  `test-python-package-release-v1.2.3`; the GitHub environments allow
  deployments from that pattern.

## Code and docs

- Public modules and functions carry Google-style docstrings (ruff `D` rules).
  The `Examples:` section is doctested, so it must match real output.
- The API Reference is generated from `src/` by mkdocstrings + api-autonav: a
  new public module needs no docs edit. Hand-written pages in `docs/` are
  listed in `nav` in `zensical.toml`.
- Public functions are re-exported in `__init__.py` and listed in `__all__`.

## CI checks required on `main`

`lint`, `test (3.11)` to `test (3.14)`, `commitlint`, `docs`, `build-package`,
`build-docker`. The ruleset matches checks by job name: renaming a job or a
matrix entry means updating the ruleset and the lists in `README.md` and
`docs/contributing.md`.

## Names

Four different names, easy to mix up:

| Name | Value |
|---|---|
| GitHub repo | `wozniakos10/test_python_package_release` |
| PyPI / Docker image | `test-python-package-release` |
| Import / `src/` dir | `test_python_package_release` |
| Docs site | `https://wozniakos10.github.io/test_python_package_release/` |

<!-- template-only -->
`scripts/init-template.sh` rewrites all of them for a new project by plain
text replacement (constants at its top). When a change adds a new place that
holds one of these names, run the script on a fresh clone and check that
`git grep` finds no template names left.
<!-- /template-only -->

## Gotchas

<!-- template-only -->
- `docs/superpowers/` holds design notes: excluded from the docs site and the
  sdist (the sdist ships only `src/`, `tests/` and metadata).
<!-- /template-only -->
- The `sync-lockfile` job in `release-please.yml` commits `uv.lock` to the
  Release PR after the version bump; `uv.lock` records the project version.
- Pre-commit runs ruff through `uv run`, so hooks and CI share the version
  pinned in `uv.lock`.
