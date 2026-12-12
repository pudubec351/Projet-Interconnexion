set -e
ip link set eth1 up
#ip addr add 10.1.30.2/24 dev eth1
#ip route add default via 10.1.30.1
dhclient -v eth1

# Téléphone SIP (poste 101) : baresip, enregistré auprès du PBX 10.1.40.5
sh /srv/telephone/demarrer.sh 101 </dev/null
