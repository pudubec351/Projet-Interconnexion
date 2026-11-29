# Tests du poste salarié pc1 (VLAN 20) : DHCP via le relais, DNS, web, et règles du pare-feu

# Adressage automatique (étape 4)
verifie_sortie "adresse obtenue par DHCP dans le VLAN 20" "10\.1\.20\.1[0-9]{2}/24" sur pc1_E1 ip -4 -br addr show eth1
verifie_sortie "passerelle reçue : 10.1.20.1" "default via 10.1.20.1" sur pc1_E1 ip route
verifie_sortie "DNS reçu : 10.1.40.4" "nameserver 10\.1\.40\.4" sur pc1_E1 cat /etc/resolv.conf

# Flux autorisés à travers le pare-feu
verifie "ping de la passerelle (INPUT ICMP)" sur pc1_E1 ping -c1 -W2 10.1.20.1
verifie_sortie "ping de ns1 à travers le routeur (FORWARD ICMP, ttl=63)" "ttl=63" sur pc1_E1 ping -c1 -W2 10.1.40.4
verifie_sortie "DNS en UDP vers ns1" "^10\.1\.40\.7$" sur pc1_E1 dig +short @10.1.40.4 www.sw1.as1
verifie_sortie "DNS en TCP vers ns1" "^10\.1\.40\.7$" sur pc1_E1 dig +short +tcp @10.1.40.4 www.sw1.as1
verifie_sortie "résolution par nom (resolv.conf)" "^10\.1\.40\.7$" sur pc1_E1 dig +short www.sw1.as1
verifie_sortie "site web http://www.sw1.as1" "Ent1" sur pc1_E1 curl -s -m 3 http://www.sw1.as1

# Flux bloqués (DROP du pare-feu)
tcp_bloque pc1_E1 10.1.40.3 389 "LDAP (389) bloqué depuis le VLAN 20"
