FROM ghcr.io/astral-sh/uv:python3.13-bookworm-slim AS builder

WORKDIR /app
COPY pyproject.toml uv.lock README.md LICENSE ./
COPY src ./src
RUN uv build --wheel --out-dir /dist

FROM python:3.13-slim

LABEL org.opencontainers.image.source="https://github.com/wozniakos10/test_python_package_release"

COPY --from=builder /dist/*.whl /tmp/
RUN pip install --no-cache-dir /tmp/*.whl && rm /tmp/*.whl

RUN useradd --create-home appuser
USER appuser

CMD ["python", "-c", "import test_python_package_release as p; print(f'test-python-package-release {p.__version__}'); print('2 + 3 =', p.add(2, 3))"]
