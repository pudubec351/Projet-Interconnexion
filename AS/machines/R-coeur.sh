set -e
# R-coeur : routeur central de l'AS (relié aux 3 autres + LAN des services)

ip addr add 120.0.16.1/32 dev lo            # loopback = identifiant OSPF (router-id)

ip link set eth1 up
ip addr add 120.0.16.65/30 dev eth1         # vers R-acc-part
ip link set eth2 up
ip addr add 120.0.16.69/30 dev eth2         # vers R-acc-ent
ip link set eth3 up
ip addr add 120.0.16.77/30 dev eth3         # vers R-bordure
ip link set eth4 up
ip addr add 120.0.16.129/26 dev eth4        # LAN des services (DNS du FAI)

sysctl -w net.ipv4.ip_forward=1             # active le routage

# FRR : on active le démon OSPF, on installe la configuration, on démarre
sed -i 's/^ospfd=no/ospfd=yes/' /etc/frr/daemons
cp /srv/frr/R-coeur.conf /etc/frr/frr.conf
chown frr:frr /etc/frr/frr.conf
/usr/lib/frr/frrinit.sh start