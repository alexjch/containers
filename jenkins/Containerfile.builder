# SSH builder for Jenkins: Jenkins logs in as "jenkins" and runs its jobs here.
#
# Build from project root directory:
#   podman build --pull=newer -t jenkins-builder:latest -f jenkins/Containerfile.builder .
#
# Run, with the public half of the key Jenkins will use:
#   podman run -d --name jenkins-builder --network jenkins-net \
#       -e JENKINS_PUBKEY="$(cat ~/.ssh/jenkins_builder.pub)" \
#       -v jenkins-builder-home:/home/jenkins \
#       -v jenkins-builder-hostkeys:/etc/ssh/hostkeys \
#       jenkins-builder:latest

FROM registry.fedoraproject.org/fedora:latest

# Jenkins starts its agent process over SSH, which needs Java on the builder.
# Add the tools your jobs need to this list.
RUN dnf -y install --setopt=install_weak_deps=False \
    openssh-server \
    openssh-clients \
    java-25-openjdk-devel \
    git \
    gcc \
    gcc-c++ \
    make && \
    dnf clean all

# Fixed UID/GID: files in an existing workspace volume stay usable after a rebuild.
RUN groupadd -g 1000 jenkins && \
    useradd -m -u 1000 -g jenkins -s /bin/bash jenkins

# Only the jenkins user can log in, and only with a key.
COPY <<'EOF' /etc/ssh/sshd_config.d/00-builder.conf
HostKey /etc/ssh/hostkeys/ssh_host_ed25519_key
AuthorizedKeysFile /etc/ssh/authorized_keys.d/%u
AllowUsers jenkins
PermitRootLogin no
PasswordAuthentication no
KbdInteractiveAuthentication no
EOF

COPY --chmod=755 <<'EOF' /usr/local/bin/entrypoint.sh
#!/bin/bash
# Install the public key Jenkins logs in with, then run sshd in the foreground.
set -euo pipefail

if [ -z "${JENKINS_PUBKEY:-}" ]; then
    echo "JENKINS_PUBKEY is not set: pass the SSH public key Jenkins will use." >&2
    exit 1
fi

# Owned by root, so a job cannot change who is allowed to log in.
install -d -m 755 /etc/ssh/authorized_keys.d
printf '%s\n' "$JENKINS_PUBKEY" > /etc/ssh/authorized_keys.d/jenkins
chmod 644 /etc/ssh/authorized_keys.d/jenkins

hostkey=/etc/ssh/hostkeys/ssh_host_ed25519_key
[ -f "$hostkey" ] || ssh-keygen -q -t ed25519 -N '' -C jenkins-builder -f "$hostkey"

exec /usr/sbin/sshd -D -e
EOF

# Workspaces, and the host key (so the builder keeps its identity when recreated)
VOLUME ["/home/jenkins", "/etc/ssh/hostkeys"]

EXPOSE 22

CMD ["/usr/local/bin/entrypoint.sh"]
