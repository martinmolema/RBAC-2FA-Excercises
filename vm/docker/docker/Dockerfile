FROM debian:latest

RUN apt update && apt upgrade -y && apt install -y openssh-server samba sudo cron sudo bash-completion

RUN useradd -m -s /bin/bash docent &&  \
    echo 'docent:docent' | chpasswd && \
    usermod -aG sudo docent && \
    usermod -aG users docent && \
    mkdir -p /home/docent/repo && \
    chown -R docent:docent /home/docent

RUN apt-get update && apt-get install -y locales \
    && sed -i '/nl_NL.UTF-8/s/^# //' /etc/locale.gen \
    && locale-gen nl_NL.UTF-8 \
    && rm -rf /var/lib/apt/lists/*

ENV LANG=nl_NL.UTF-8
ENV LC_CTYPE=nl_NL.UTF-8
ENV LC_COLLATE=nl_NL.UTF-8

# COPY samba.conf /etc/samba \

RUN mkdir -p /run/sshd && \
        ssh-keygen -A

CMD ["/usr/sbin/sshd", "-D"]