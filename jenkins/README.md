# jenkins

[Jenkins](https://www.jenkins.io/) LTS on Fedora Server 43 with OpenJDK 21. systemd runs as PID 1 and manages the `jenkins` service.

## Build

Build from project root directory.

```
podman build -t jenkins:latest -f jenkins/Dockerfile .
```

## Usage

Create a network and start Jenkins. Podman detects systemd and sets up what it needs, so `--privileged` is not required.

```
./common/ensure-network.sh jenkins-net

podman run -d --name jenkins \
    --network jenkins-net \
    -p 127.0.0.1:8080:8080 \
    -v jenkins-home:/var/lib/jenkins \
    jenkins:latest
```

Open http://localhost:8080 and unlock it with the initial password:

```
podman exec jenkins cat /var/lib/jenkins/secrets/initialAdminPassword
```

Port 8080 is only published on localhost. Use `-p 8080:8080` to reach it from other machines.

Jobs, plugins and configuration are kept in the `jenkins-home` volume, so the container can be removed and recreated.

## Connecting to peer containers

Containers on `jenkins-net` reach each other by name. Their ports do not need to be published.

```
podman run -d --name web --network jenkins-net docker.io/library/python:3.13 python -m http.server 8000
```

From an "Execute shell" step in a job:

```
curl -fsS http://web:8000/
```

To attach a container that is already running on another bridge network:

```
podman network connect jenkins-net <container>
```

Use a network you created: the default `podman` network does not resolve container names.

## Logs

```
podman exec jenkins systemctl status jenkins
podman exec jenkins journalctl -u jenkins -f
```
