# whisperX

[whisperX](https://github.com/m-bain/whisperX) is a project that provides automatic speech recognition.

## Build

Build from project root directory.

```
podman build --build-arg="PASSWORD=password" -t coder:latest -f coder/Dokerfile .
```

## Usage

Run container in background with current working directory mapped to `/workdir` directory in the container.

```
# Start comtainer in background with port in container map to port in the host.

```
