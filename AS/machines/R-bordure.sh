set -e
# R-bordure : futur point de sortie de l'AS (eBGP à l'étape 8)

ip addr add 120.0.16.4/32 dev lo

ip link set eth1 up
ip addr add 120.0.16.78/30 dev eth1         # vers R-coeur

sysctl -w net.ipv4.ip_forward=1

sed -i 's/^ospfd=no/ospfd=yes/' /etc/frr/daemons
cp /srv/frr/R-bordure.conf /etc/frr/frr.conf
chown frr:frr /etc/frr/frr.conf
/usr/lib/frr/frrinit.sh start