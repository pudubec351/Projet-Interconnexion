# Routeur de l'AS : FRR + serveur DHCP (pour R-acc-part)
FROM alpine-base
RUN apt-get update && apt-get install -y --no-install-recommends \
        frr isc-dhcp-server \
    && rm -rf /var/lib/apt/lists/* \
    && touch /var/lib/dhcp/dhcpd.leases