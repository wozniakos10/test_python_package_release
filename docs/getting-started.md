# Getting started

## Installation

The package is published on [PyPI](https://pypi.org/p/test-python-package-release)
and supports Python 3.11, 3.12 and 3.13.

=== "uv"

    ```bash
    uv add test-python-package-release
    ```

=== "pip"

    ```bash
    pip install test-python-package-release
    ```

## Usage

Every public function is available from the top-level package:

```python
from test_python_package_release import divide, truncate

divide(10, 4)                 # 2.5
truncate("Hello world", 8)    # see the API Reference for exact behavior
```

Functions that cannot produce a result raise a standard exception, for example
`divide(1, 0)` raises `ZeroDivisionError`. Each function's page in the
**API Reference** lists its arguments, return value, raised exceptions and
runnable examples.
