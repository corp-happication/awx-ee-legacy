FROM quay.io/ansible/awx-ee:24.6.1

USER root

RUN update-crypto-policies --set LEGACY

USER 1000
