FROM registry.access.redhat.com/ubi8/ubi:latest

USER root

RUN dnf -y module enable python38 \
 && dnf -y install \
      python38 python38-pip python38-devel \
      openssh-clients sshpass git rsync \
      crypto-policies crypto-policies-scripts \
      gcc make \
 && dnf clean all \
 && alternatives --set python3 /usr/bin/python3.8 \
 && python3 -m pip install --no-cache-dir --upgrade "pip<24" "setuptools<60" wheel \
 && python3 -m pip install --no-cache-dir \
      "ansible==2.9.27" \
      "ansible-runner==2.3.6" \
      "jinja2<3.1" "MarkupSafe<2.1" \
 && dnf -y remove gcc make \
 && dnf clean all

RUN groupadd -g 1000 runner \
 && useradd  -u 1000 -g 0 -G runner -d /home/runner -m -s /bin/bash runner \
 && mkdir -p /runner/inventory /runner/project /runner/artifacts /runner/env \
 && chown -R 1000:0 /runner /home/runner \
 && chmod -R g=u /runner /home/runner

COPY files/ssh/99-awx-ee-legacy.conf /etc/ssh/ssh_config.d/99-awx-ee-legacy.conf

RUN set -eux; \
    grep -q 'ssh_config\.d/\*\.conf' /etc/ssh/ssh_config \
      || printf '\nInclude /etc/ssh/ssh_config.d/*.conf\n' >> /etc/ssh/ssh_config; \
    update-crypto-policies --set LEGACY

ENV HOME=/home/runner
WORKDIR /runner
USER 1000
