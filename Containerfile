FROM registry.access.redhat.com/ubi9/ubi:latest

USER root

COPY files/ansible/ansible.cfg /etc/ansible/ansible.cfg
COPY files/ansible/module_utils/six/__init__.py /tmp/ansible-module_utils-six-init.py
COPY files/ssh/99-awx-ee-legacy.conf /etc/ssh/ssh_config.d/99-awx-ee-legacy.conf

RUN dnf -y install \
      python3 python3-pip python3-devel \
      openssh-clients sshpass git rsync \
      crypto-policies crypto-policies-scripts \
      gcc make \
 && dnf clean all \
 && python3 -m pip install --no-cache-dir --upgrade "pip<24" "setuptools<60" wheel \
 && python3 -m pip install --no-cache-dir \
      "ansible==2.9.27" \
      "ansible-runner==2.3.6" \
      "jinja2<3.1" "MarkupSafe<2.1" \
 && python3 - <<'PY'
import ansible.module_utils.six as sixmod
import shutil
shutil.copyfile('/tmp/ansible-module_utils-six-init.py', sixmod.__file__)
PY

RUN dnf -y remove gcc make \
 && dnf clean all \
 && rm -f /tmp/ansible-module_utils-six-init.py

RUN groupadd -g 1000 runner \
 && useradd  -u 1000 -g 0 -G runner -d /home/runner -m -s /bin/bash runner \
 && mkdir -p /runner/inventory /runner/project /runner/artifacts /runner/env \
 && chown -R 1000:0 /runner /home/runner \
 && chmod -R g=u /runner /home/runner

RUN set -eux; \
    grep -q 'ssh_config\.d/\*\.conf' /etc/ssh/ssh_config \
      || printf '\nInclude /etc/ssh/ssh_config.d/*.conf\n' >> /etc/ssh/ssh_config; \
    update-crypto-policies --set LEGACY

ENV HOME=/home/runner
WORKDIR /runner
USER 1000
