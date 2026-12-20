FROM registry.fedoraproject.org/fedora:43

# Turn the container base image into the Fedora Server edition.
RUN dnf -y swap fedora-release-container fedora-release-server && \
    dnf clean all

ADD https://pkg.jenkins.io/rpm-stable/jenkins.repo /etc/yum.repos.d/jenkins.repo

# Fixed UID/GID: files in an existing data volume stay readable after a rebuild.
RUN groupadd -r -g 970 jenkins && \
    useradd -r -u 970 -g jenkins -d /var/lib/jenkins -s /bin/false jenkins

# java-*-devel provides the full JDK, so jobs can compile and not only run Java.
# git and openssh-clients are there for the jobs.
# Weak dependencies pull in services that cannot run in a container.
RUN dnf -y install --setopt=install_weak_deps=False \
    systemd \
    java-21-openjdk-devel \
    jenkins \
    fontconfig \
    git \
    openssh-clients && \
    dnf clean all

RUN systemctl enable jenkins.service

# Jobs, plugins, credentials and configuration
VOLUME /var/lib/jenkins

EXPOSE 8080

# systemd shuts down cleanly on SIGRTMIN+3, not on SIGTERM
STOPSIGNAL SIGRTMIN+3

CMD ["/usr/sbin/init"]
