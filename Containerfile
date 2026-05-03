FROM quay.io/ansible/awx-ee:24.6.1

USER root

COPY files/ssh/99-awx-ee-legacy.conf /etc/ssh/ssh_config.d/99-awx-ee-legacy.conf

RUN set -eux; \
    grep -q 'ssh_config\.d/\*\.conf' /etc/ssh/ssh_config || printf '\nInclude /etc/ssh/ssh_config.d/*.conf\n' >> /etc/ssh/ssh_config; \
    update-crypto-policies --set LEGACY

USER 1000
