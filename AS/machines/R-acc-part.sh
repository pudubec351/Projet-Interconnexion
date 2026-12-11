set -e
# R-acc-part : routeur d'accès des particuliers

ip addr add 120.0.16.2/32 dev lo

ip link set eth1 up
ip addr add 120.0.16.66/30 dev eth1         # vers R-coeur
ip link set eth2 up
ip addr add 120.0.16.73/30 dev eth2         # vers R-acc-ent
ip link set eth3 up
ip addr add 120.0.17.1/24 dev eth3          # réseau de collecte (box des clients)

sysctl -w net.ipv4.ip_forward=1

sed -i 's/^ospfd=no/ospfd=yes/' /etc/frr/daemons
cp /srv/frr/R-acc-part.conf /etc/frr/frr.conf
chown frr:frr /etc/frr/frr.conf
/usr/lib/frr/frrinit.sh start

# Serveur DHCP du réseau de collecte (comme au TP4)
touch /var/lib/dhcp/dhcpd.leases
rm -f /run/dhcpd.pid
dhcpd -4 -cf /srv/dhcp/dhcpd-collecte.conf eth3