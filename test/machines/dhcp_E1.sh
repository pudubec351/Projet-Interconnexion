# Tests du serveur DHCP (étape 4) : isc-dhcp-server derrière le relais du routeur

adresse dhcp_E1 eth1 10.1.40.2/24
verifie_sortie "passerelle 10.1.40.1" "default via 10.1.40.1" sur dhcp_E1 ip route
verifie "dhcpd.conf syntaxiquement valide" sur dhcp_E1 dhcpd -t -q -cf /etc/dhcp/dhcpd.conf
processus dhcp_E1 dhcpd

# Les baux prouvent que les requêtes des VLANs 20 et 30 sont arrivées via le relais
verifie_sortie "bail attribué dans le VLAN 20 (pc1)"       "^lease 10\.1\.20\." sur dhcp_E1 cat /var/lib/dhcp/dhcpd.leases
verifie_sortie "bail attribué dans le VLAN 30 (téléphone)" "^lease 10\.1\.30\." sur dhcp_E1 cat /var/lib/dhcp/dhcpd.leases
