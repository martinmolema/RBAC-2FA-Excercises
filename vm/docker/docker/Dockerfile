FROM debian:latest

RUN apt update && apt upgrade -y && apt install -y openssh-server samba sudo cron

RUN useradd docent &&  \
    echo 'docent:docent' | chpasswd && \
    usermod -aG sudo docent && \
    mkdir -p /home/docent/repo && \
    chown docent:docent /home/docent/repo

# COPY samba.conf /etc/samba \

RUN mkdir -p /run/sshd && \
        ssh-keygen -A

CMD ["/usr/sbin/sshd", "-D"]