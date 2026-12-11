FROM alpine-base
RUN apt-get update && apt-get install -y --no-install-recommends \
        iptables conntrack isc-dhcp-server \
    && rm -rf /var/lib/apt/lists/* \
    && touch /var/lib/dhcp/dhcpd.leases
COPY resolv-docker /etc/dhcp/dhclient-enter-hooks.d/resolv-docker
