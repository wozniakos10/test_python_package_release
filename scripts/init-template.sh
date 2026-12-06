#!/usr/bin/env bash
# Turn a fresh copy of this template into your own package.
#
# Usage (run once, from the repository root, on a clean working tree):
#   scripts/init-template.sh
#   scripts/init-template.sh --name my-lib --description "My library" \
#     --author "Jane Doe" --email jane@example.com --github jane/my-lib
#
# Missing values are asked for interactively. Defaults come from git config
# and the `origin` remote.

set -euo pipefail

TEMPLATE_NAME="test-python-package-release"
TEMPLATE_MODULE="test_python_package_release"
TEMPLATE_REPO="wozniakos10/test_python_package_release"
TEMPLATE_DESCRIPTION="Template library demonstrating Python package release CI/CD"
TEMPLATE_AUTHOR="Dawid Wozniak"
TEMPLATE_EMAIL="wozniakos10@gmail.com"

die() { echo "error: $*" >&2; exit 1; }

usage() {
  sed -n '2,10p' "$0" | sed 's/^# \{0,1\}//'
  exit "${1:-0}"
}

name="" description="" author="" email="" github=""
while [[ $# -gt 0 ]]; do
  case "$1" in
    --name) name="$2"; shift 2 ;;
    --description) description="$2"; shift 2 ;;
    --author) author="$2"; shift 2 ;;
    --email) email="$2"; shift 2 ;;
    --github) github="$2"; shift 2 ;;
    -h | --help) usage ;;
    *) echo "unknown option: $1" >&2; usage 1 ;;
  esac
done

cd "$(git rev-parse --show-toplevel 2>/dev/null)" || die "run this inside the git repository"
[[ -d "src/$TEMPLATE_MODULE" ]] || die "template already initialized (src/$TEMPLATE_MODULE not found)"
[[ -z "$(git status --porcelain --untracked-files=no)" ]] \
  || die "commit or stash your changes first, so the result is easy to review and revert"

remote_repo() {
  git remote get-url origin 2>/dev/null \
    | sed -E 's#^(git@github\.com:|https://github\.com/)##; s#\.git$##' || true
}

ask() {
  local var="$1" prompt="$2" default="$3" reply
  [[ -n "${!var}" ]] && return
  read -r -p "$prompt${default:+ [$default]}: " reply
  printf -v "$var" '%s' "${reply:-$default}"
  [[ -n "${!var}" ]] || die "$prompt is required"
}

ask name "Package name on PyPI (kebab-case)" ""
ask description "One-line description" ""
ask author "Author name" "$(git config user.name || true)"
ask email "Author email" "$(git config user.email || true)"
ask github "GitHub repository (owner/repo)" "$(remote_repo)"

[[ "$name" =~ ^[a-z][a-z0-9-]*[a-z0-9]$ ]] \
  || die "package name must be lowercase letters, digits and dashes (e.g. my-lib)"
for value in "$description" "$author" "$email"; do
  [[ "$value" != *'"'* && "$value" != *\\* ]] || die "values must not contain \" or \\"
done
[[ "$description" =~ [.!?]$ ]] || description="$description."
[[ "$github" =~ ^[A-Za-z0-9_.-]+/[A-Za-z0-9_.-]+$ ]] || die "GitHub repository must be owner/repo"

module="${name//-/_}"
owner="${github%%/*}"
repo="${github#*/}"
year="$(date +%Y)"

echo
echo "  package:  $name (import $module)"
echo "  repo:     https://github.com/$github"
echo "  docs:     https://$owner.github.io/$repo/"
echo "  author:   $author <$email>"
echo
read -r -p "Apply? [y/N] " confirm
[[ "$confirm" =~ ^[Yy]$ ]] || die "aborted"

# Replace literal text in every tracked text file (except history and this script).
replace() {
  local file
  while IFS= read -r -d '' file; do
    grep -qIF -- "$1" "$file" 2>/dev/null || continue
    FROM="$1" TO="$2" perl -pi -e 's/\Q$ENV{FROM}\E/$ENV{TO}/g' "$file"
  done < <(git ls-files -z -- . ':!uv.lock' ':!CHANGELOG.md' ':!scripts/init-template.sh')
}

echo "==> Removing template examples and history"
git rm -rq --ignore-unmatch \
  "src/$TEMPLATE_MODULE/calculator.py" "src/$TEMPLATE_MODULE/strings.py" \
  tests/test_calculator.py tests/test_strings.py docs/superpowers

echo "==> Renaming the package"
git mv "src/$TEMPLATE_MODULE" "src/$module"
replace "$TEMPLATE_EMAIL" "$email"
replace "$TEMPLATE_REPO" "$github"
replace "${TEMPLATE_REPO%%/*}.github.io/$TEMPLATE_MODULE" "$owner.github.io/$repo"
replace "$TEMPLATE_MODULE" "$module"
replace "$TEMPLATE_NAME" "$name"
replace "$TEMPLATE_DESCRIPTION" "$description"
replace "$TEMPLATE_AUTHOR" "$author"
YEAR="$year" AUTHOR="$author" perl -pi -e 's/^Copyright \(c\) \d{4} .*/Copyright (c) $ENV{YEAR} $ENV{AUTHOR}/' LICENSE

echo "==> Writing a minimal starter module"
cat > "src/$module/__init__.py" <<EOF
"""$description"""

__version__ = "0.0.0"  # managed by release-please

from $module.core import greet

__all__ = ["greet"]
EOF

cat > "src/$module/core.py" <<'EOF'
"""Core functionality."""


def greet(name: str) -> str:
    """Return a greeting for ``name``.

    Args:
        name: Who to greet.

    Returns:
        The greeting.

    Examples:
        >>> greet("world")
        'Hello, world!'
    """
    return f"Hello, {name}!"
EOF

cat > tests/test_core.py <<EOF
from $module import greet


def test_greet():
    assert greet("Ada") == "Hello, Ada!"
EOF

cat > docs/index.md <<EOF
# $name

$description

\`\`\`python
>>> from $module import greet
>>> greet("world")
'Hello, world!'
\`\`\`

See [Getting started](getting-started.md) to install the package, and the
**API Reference** for every function, generated from the docstrings.
EOF

perl -0pi -e "s/## Usage\n.*?(?=\n## |\z)/## Usage\n\n\`\`\`python\nfrom $module import greet\n\ngreet(\"world\")  # 'Hello, world!'\n\`\`\`\n/s" \
  docs/getting-started.md

perl -0pi -e 's/<!-- template-only -->.*?<!-- \/template-only -->\n//gs; s/\n{3,}/\n\n/g' AGENTS.md

echo "==> Resetting version and changelog"
perl -pi -e 's/^version = ".*"/version = "0.0.0"/' pyproject.toml
printf '{\n  ".": "0.0.0"\n}\n' > .github/.release-please-manifest.json
printf '# Changelog\n' > CHANGELOG.md

if command -v uv >/dev/null; then
  echo "==> Updating uv.lock"
  uv lock --quiet
fi

git add -A -- src tests docs .github pyproject.toml uv.lock zensical.toml \
  README.md LICENSE Dockerfile CHANGELOG.md AGENTS.md

cat <<EOF

Done. Review the changes with:  git status && git diff --cached

Next steps:
  1. uv sync --group dev && uv run pytest
  2. git commit -m "chore: initialize from template"
  3. Configure GitHub, PyPI and Docker Hub: README, "Configure GitHub and services".
  4. Delete this script if you like: git rm scripts/init-template.sh
EOF
