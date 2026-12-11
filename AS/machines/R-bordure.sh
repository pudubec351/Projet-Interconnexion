set -e
# R-bordure : point de sortie de l'AS 

ip addr add 120.0.16.4/32 dev lo

ip link set eth1 up
ip addr add 120.0.16.78/30 dev eth1         # vers R-coeur


# Pour l'interco
# Adresses à changer !
ip link set eth2 up
ip addr add 120.0.31.253/30 dev eth2
ip link set eth3 up
ip addr add 120.0.15.254/30 dev eth3
ip link set eth4 up
ip addr add 120.0.

sysctl -w net.ipv4.ip_forward=1

sed -i 's/^ospfd=no/ospfd=yes/' /etc/frr/daemons
sed -i 's/^bgpd=no/bgpd=yes/' /etc/frr/daemons
cp /srv/frr/R-bordure.conf /etc/frr/frr.conf
chown frr:frr /etc/frr/frr.conf
/usr/lib/frr/frrinit.sh start