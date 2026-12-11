set -e
# box_P1 : box du particulier. eth1 = côté FAI, eth2 = côté maison

# Côté FAI : tout vient du DHCP du FAI ("sans configuration")
ip link set eth1 up
dhclient -v eth1

# Côté maison
ip link set eth2 up
ip addr add 192.168.1.1/24 dev eth2

sysctl -w net.ipv4.ip_forward=1             # la box est un routeur

# NAT : ce qui sort vers le FAI prend l'adresse publique de la box
iptables -t nat -A POSTROUTING -o eth1 -j MASQUERADE

# Pare-feu : la maison peut sortir, seul le trafic de retour peut entrer
iptables -P FORWARD DROP
iptables -A FORWARD -i eth2 -o eth1 -j ACCEPT
iptables -A FORWARD -i eth1 -o eth2 -m state --state ESTABLISHED,RELATED -j ACCEPT

# Serveur DHCP pour les appareils de la maison
touch /var/lib/dhcp/dhcpd.leases
rm -f /run/dhcpd.pid
dhcpd -4 -cf /srv/dhcp/dhcpd-box.conf eth2