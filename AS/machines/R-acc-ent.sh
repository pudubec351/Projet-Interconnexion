set -e
# R-acc-ent : routeur d'accès des entreprises

ip addr add 120.0.16.3/32 dev lo

ip link set eth1 up
ip addr add 120.0.16.70/30 dev eth1         # vers R-coeur
ip link set eth2 up
ip addr add 120.0.16.74/30 dev eth2         # vers R-acc-part

# Lien vers l'entreprise (routeur_E1), seulement s'il est branché
if ip link show eth3 >/dev/null 2>&1; then
    ip link set eth3 up
    ip addr add 120.0.18.1/30 dev eth3
fi

sysctl -w net.ipv4.ip_forward=1

sed -i 's/^ospfd=no/ospfd=yes/' /etc/frr/daemons
cp /srv/frr/R-acc-ent.conf /etc/frr/frr.conf
chown frr:frr /etc/frr/frr.conf
/usr/lib/frr/frrinit.sh start