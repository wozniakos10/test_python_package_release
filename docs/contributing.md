# Contributing

## Setup

```bash
uv sync --group dev
uv run pre-commit install --hook-type pre-commit --hook-type commit-msg
```

## Quality gates

A pull request can be merged into `main` only when these CI checks are green:

| Check | What it enforces |
|---|---|
| `lint` | `ruff check` (including docstring rules), `ruff format --check`, `ty check src` |
| `test (3.11)`, `test (3.12)`, `test (3.13)`, `test (3.14)` | Unit tests and doctests pass, total coverage is at least 70% |
| `commitlint` | Every commit follows [Conventional Commits](https://www.conventionalcommits.org/) |
| `docs` | The documentation builds in strict mode |
| `build-package` | `uv build` succeeds, `twine check --strict` passes and the wheel imports |
| `build-docker` | The Docker image builds and runs |

## Writing docstrings

The API Reference is generated from docstrings, so every public module and
function needs a [Google-style](https://google.github.io/styleguide/pyguide.html#38-comments-and-docstrings)
docstring. Ruff's `D` rules fail the `lint` job when one is missing.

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

Lines starting with `>>>` are doctests: pytest runs them and compares the
output with the line below, so examples in the docs can never go stale.

## Working on the docs

```bash
uv run --group docs zensical serve    # live preview on http://localhost:8000
uv run --group docs zensical build    # strict build into site/
```
