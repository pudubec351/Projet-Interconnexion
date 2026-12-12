# Standard téléphonique (PBX) : Asterisk avec PJSIP.
# Asterisk n'existe plus dans Debian (trixie ni bookworm) : on part d'Ubuntu 24.04,
# avec les mêmes outils réseau que l'image de base.
FROM ubuntu:24.04
# policy-rc.d : empêche apt de démarrer Asterisk pendant la construction de l'image
RUN printf '#!/bin/sh\nexit 101\n' > /usr/sbin/policy-rc.d \
    && chmod +x /usr/sbin/policy-rc.d \
    && apt-get update \
    && DEBIAN_FRONTEND=noninteractive apt-get install -y --no-install-recommends \
        asterisk iproute2 iputils-ping traceroute tcpdump dnsutils curl procps isc-dhcp-client \
    && rm -f /usr/sbin/policy-rc.d \
    && rm -rf /var/lib/apt/lists/*
