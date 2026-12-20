FROM fedora:43

ARG USERNAME=coderoot
ARG PASSWORD
ARG PORT=3000
ENV CODER_HTTP_ADDRESS=0.0.0.0:$PORT

RUN dnf install -y \
    sudo \
    && dnf clean all

ADD https://coder.com/install.sh /tmp/install.sh

RUN bash /tmp/install.sh && rm /tmp/install.sh

RUN useradd -m $USERNAME && echo "$USERNAME:$PASSWORD" | chpasswd && usermod -aG wheel $USERNAME

USER $USERNAME

WORKDIR /home/$USERNAME

CMD ["/usr/bin/coder", "server"]

