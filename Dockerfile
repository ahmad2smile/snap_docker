FROM ubuntu:22.04

# Prevent interactive prompts during installation
ENV DEBIAN_FRONTEND=noninteractive

# Install systemd and snapd
RUN apt-get update && \
    apt-get install -y \
    systemd \
    systemd-sysv \
    snapd \
    apparmor \
    apparmor-utils \
    && apt-get clean \
    && rm -rf /var/lib/apt/lists/*

# Remove unnecessary systemd services
RUN cd /lib/systemd/system/sysinit.target.wants/ && \
    ls | grep -v systemd-tmpfiles-setup | xargs rm -f && \
    rm -f /lib/systemd/system/multi-user.target.wants/* \
    /etc/systemd/system/*.wants/* \
    /lib/systemd/system/local-fs.target.wants/* \
    /lib/systemd/system/sockets.target.wants/*udev* \
    /lib/systemd/system/sockets.target.wants/*initctl* \
    /lib/systemd/system/basic.target.wants/* \
    /lib/systemd/system/anaconda.target.wants/*

RUN systemctl enable snapd.service snapd.socket

# Create your custom initialization script
COPY ./post-init.sh /usr/local/bin/post-init.sh
RUN chmod +x /usr/local/bin/post-init.sh

# Create a systemd service to run your script
RUN echo '[Unit]\n\
    Description=Post-startup initialization\n\
    After=snapd.service\n\
    \n\
    [Service]\n\
    Type=oneshot\n\
    StandardOutput=journal+console\n\
    StandardError=journal+console\n\
    ExecStart=/usr/local/bin/post-init.sh\n\
    RemainAfterExit=yes\n\
    \n\
    [Install]\n\
    WantedBy=multi-user.target\n\
    ' > /etc/systemd/system/post-init.service && \
    systemctl enable post-init.service

VOLUME [ "/sys/fs/cgroup" ]

CMD ["/lib/systemd/systemd"]