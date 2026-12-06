# Docker

Every GitHub Release publishes a multi-arch image (`linux/amd64`,
`linux/arm64`) to Docker Hub with the tags `<version>`, `<major>.<minor>`,
`latest` and `sha-<commit>`.

Run the published image:

```bash
docker run --rm <dockerhub-user>/test-python-package-release:latest
```

Build and run it locally from the repository root:

```bash
docker buildx build -t test-python-package-release .
docker run --rm test-python-package-release
```

The image installs the package wheel into `python:3.13-slim` and runs as a
non-root user.
