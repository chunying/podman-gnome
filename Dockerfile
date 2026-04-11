FROM debian:trixie-slim

ARG _UID _GID
ENV USER_UID=$_UID
ENV USER_GID=$_GID

ENV DEBIAN_FRONTEND=noninteractive

# install packages
RUN apt-get update && apt-get install -y systemd systemd-sysv

# install packages
RUN mkdir /scripts

COPY scripts/pkgs-base.sh /scripts/pkgs-base.sh
RUN apt update && apt upgrade -y && bash -e /scripts/pkgs-base.sh

COPY scripts/pkgs-extra.sh /scripts/pkgs-extra.sh
RUN apt update && apt upgrade -y && bash -e /scripts/pkgs-extra.sh

# install VScode
COPY ./scripts/pkgs-vscode.sh /scripts/pkgs-vscode.sh
RUN bash -e /scripts/pkgs-vscode.sh

# setup PATH
RUN echo 'export PATH="/opt/anaconda3/bin:/opt/codeql:$PATH"' >> /etc/bash.bashrc

# setup user & vnc
RUN groupadd -g $USER_GID -o usergroup
RUN useradd -u $USER_UID -g $USER_GID -G sudo -m -s /bin/bash -o user
RUN cp /etc/skel/.[a-z]* /home/user/
RUN echo "user:password" | chpasswd
RUN mkdir -p /home/user/.config/tigervnc/
RUN echo "desktop" | vncpasswd -f > /home/user/.config/tigervnc/passwd
COPY scripts/conf/dot.xsession /home/user/.config/tigervnc/xstartup
COPY scripts/conf/dot.vnc.config /home/user/.config/tigervnc/config
RUN chmod 0600 /home/user/.config/tigervnc/passwd
RUN chown -R user:usergroup /home/user
#RUN su - user -c 'ln -s ./.config/tigervnc /home/user/.vnc'
RUN echo :10=user >> /etc/tigervnc/vncserver.users

# locale
ENV LANGUAGE=en_US.UTF-8
ENV LANG=en_US.UTF-8
ENV LC_ALL=en_US.UTF-8
RUN echo "en_US.UTF-8 UTF-8" > /etc/locale.gen && /usr/sbin/locale-gen

# setup rdp
COPY scripts/conf/xrdp.ini /etc/xrdp/xrdp.ini

# allow sudo
RUN echo "user ALL=(ALL:ALL) NOPASSWD: ALL" > /etc/sudoers.d/user \
	&& chmod 440 /etc/sudoers.d/user

ENV container=docker

# Disable & Enable services
#RUN systemctl mask polkit
RUN systemctl mask bluetooth colord low-memory-monitor rtkit-daemon
RUN systemctl enable xrdp-sesman
RUN systemctl enable xrdp
RUN systemctl enable tigervncserver@:10.service

# Systemd expects to find its init process at /lib/systemd/systemd
STOPSIGNAL SIGRTMIN+3

CMD [ "/lib/systemd/systemd" ]
