# Tests du téléphone SIP (VLAN 30) : DHCP via le relais, DNS, et isolement par le pare-feu

# Adressage automatique (étape 4)
verifie_sortie "adresse obtenue par DHCP dans le VLAN 30" "10\.1\.30\.1[0-9]{2}/24" sur TelephoneSIP_E1 ip -4 -br addr show eth1
verifie_sortie "passerelle reçue : 10.1.30.1" "default via 10.1.30.1" sur TelephoneSIP_E1 ip route

# Flux autorisés
verifie "ping de la passerelle" sur TelephoneSIP_E1 ping -c1 -W2 10.1.30.1
verifie_sortie "DNS vers ns1" "^10\.1\.40\.7$" sur TelephoneSIP_E1 dig +short @10.1.40.4 www.sw1.as1

# Flux bloqués : un téléphone ne parle qu'au DNS et (plus tard) au pbx
tcp_bloque TelephoneSIP_E1 10.1.40.7 80  "web (80) bloqué depuis le VLAN 30"
tcp_bloque TelephoneSIP_E1 10.1.40.3 389 "LDAP (389) bloqué depuis le VLAN 30"

# Étape 6 (VoIP) : à ajouter quand pbx_E1 sera configuré
