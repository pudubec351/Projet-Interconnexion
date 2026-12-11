set -e
# dns_FAI : serveur DNS du FAI (récursif pour les clients + autoritaire sur la zone as1.)

ip link set eth1 up
ip addr add 120.0.16.130/26 dev eth1
ip route add default via 120.0.16.129       # passerelle = R-coeur

named-checkconf                             # vérifie la syntaxe (aucune sortie = OK)
named-checkzone as1 /etc/bind/db.as1        # vérifie la zone (doit finir par OK)
mkdir -p /run/named
chown bind:bind /run/named
named -u bind                               # démarre le serveur