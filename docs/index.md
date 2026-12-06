# test-python-package-release

A small template library that demonstrates a complete CI/CD pipeline for a
Python package: linting, tests with a coverage gate, automated releases with
release-please, and publishing to PyPI, Docker Hub and this documentation site.

The library itself ships two groups of helpers:

- **Calculator**: `add`, `subtract`, `multiply`, `divide`, `power`, `modulo`,
  `sqrt`, `is_divisible`
- **Strings**: `reverse_string`, `count_words`, `truncate`, `snake_to_camel`,
  `camel_to_snake`

```python
>>> from test_python_package_release import add, snake_to_camel
>>> add(2, 3)
5
>>> snake_to_camel("hello_world")
'helloWorld'
```

Head to [Getting started](getting-started.md) to install the package, or browse
the **API Reference** in the navigation for every function, generated directly
from the docstrings in the source code.
