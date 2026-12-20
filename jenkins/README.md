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

Port 8080 is only published on localhost. Use `-p 8080:8080` to reach it from other machines, alternatively tunnel the traffic using:
`ssh -L -N 8080:localhost:8080 <user>@<remote host>`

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

## Builder

`Containerfile.builder` is a second container that runs the jobs. Jenkins logs in over SSH as the `jenkins` user and starts its agent there. It is based on the latest Fedora and includes sshd, OpenJDK 25, git, gcc, g++ and make.

### Build and start

Run from project root directory. The key pair is what Jenkins uses to log in; the builder only gets the public half.

```
podman build --pull=newer -t jenkins-builder:latest -f jenkins/Containerfile.builder .

ssh-keygen -t ed25519 -N '' -f ~/.ssh/jenkins_builder

podman run -d --name jenkins-builder \
    --network jenkins-net \
    -e JENKINS_PUBKEY="$(cat ~/.ssh/jenkins_builder.pub)" \
    -v jenkins-builder-home:/home/jenkins \
    -v jenkins-builder-hostkeys:/etc/ssh/hostkeys \
    jenkins-builder:latest
```

The volumes keep the workspaces and the SSH host key when the container is recreated. Port 22 is not published: only containers on `jenkins-net` need it.

### Connect it to Jenkins

1. Install the **SSH Build Agents** plugin if it is missing.
2. In **Manage Jenkins > Nodes**, add a permanent agent:
   - Remote root directory: `/home/jenkins`
   - Labels: `builder`
   - Launch method: **Launch agents via SSH**
   - Host: `jenkins-builder`
   - Credentials: **SSH Username with private key**, username `jenkins`, and the contents of `~/.ssh/jenkins_builder`
   - Host Key Verification Strategy: **Manually trusted key**
3. Set the number of executors of the **Built-In Node** to 0, so jobs only run on builders.

If the agent does not connect, check `podman logs jenkins-builder` and the agent log in Jenkins.

### Extend the builder

To add what a workload needs, create an image on top of the builder. SSH, the `jenkins` user and the start command are inherited. For example, `jenkins/Containerfile.builder-cmake` for C++ projects using CMake and Boost:

```
FROM localhost/jenkins-builder:latest

RUN dnf -y install --setopt=install_weak_deps=False \
    cmake \
    ninja-build \
    boost-devel && \
    dnf clean all
```

Build and start it next to the first one, with its own name and volumes:

```
podman build -t jenkins-builder-cmake:latest -f jenkins/Containerfile.builder-cmake .

podman run -d --name jenkins-builder-cmake \
    --network jenkins-net \
    -e JENKINS_PUBKEY="$(cat ~/.ssh/jenkins_builder.pub)" \
    -v jenkins-builder-cmake-home:/home/jenkins \
    -v jenkins-builder-cmake-hostkeys:/etc/ssh/hostkeys \
    jenkins-builder-cmake:latest
```

Add it in Jenkins as another agent, with host `jenkins-builder-cmake` and label `cmake`. The same credentials work. Jobs select a builder by label:

```
pipeline {
    agent { label 'cmake' }
    stages {
        stage('Build') {
            steps {
                sh 'cmake -G Ninja -B build && cmake --build build'
            }
        }
    }
}
```

Rebuild the extended image after rebuilding `jenkins-builder`, so it picks up the changes.

## Logs

```
podman exec jenkins systemctl status jenkins
podman exec jenkins journalctl -u jenkins -f
```
