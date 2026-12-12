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

# ---------------------------------------------------------------- Étape 6 : téléphonie (softphone 102)
verifie "ping du PBX 10.1.40.5 à travers le routeur" sur pc1_E1 ping -c1 -W2 10.1.40.5
verifie_sortie "le PBX a un nom : pbx.sw1.as1" "^10\.1\.40\.5$" sur pc1_E1 dig +short pbx.sw1.as1
tcp_bloque pc1_E1 10.1.40.5 5060 "SIP en TCP (5060) bloqué : seul l'UDP est autorisé vers le PBX"
processus pc1_E1 baresip
attendre 20 "le poste 102 est enregistré auprès du PBX (REGISTER / 200 OK)" sur pc1_E1 tel enregistre

# Appel 102 -> 101 (sens inverse : c'est le PBX qui lance l'INVITE vers le téléphone du VLAN 30)
sur pc1_E1 tel appeler 101 >/dev/null 2>&1
attendre 10 "appel 102 -> 101 établi (2 canaux Up dans le PBX)" canaux_up_au_moins 2
sleep 1
verifie "la voix arrive jusqu'au softphone 102" voix_recue pc1_E1
verifie "la voix arrive jusqu'au téléphone 101" voix_recue TelephoneSIP_E1
sur pc1_E1 tel raccrocher >/dev/null 2>&1
attendre 10 "appel terminé : plus aucun canal dans le PBX" aucun_canal

# Test d'écho (poste 600) : le PBX renvoie la voix reçue, preuve d'un aller-retour complet avec un seul poste
sur pc1_E1 tel appeler 600 >/dev/null 2>&1
attendre 10 "appel 102 -> 600 (écho) : le PBX a décroché" canal_application Echo
sleep 1
verifie "la voix renvoyée par le PBX revient jusqu'au softphone 102" voix_recue pc1_E1
sur pc1_E1 tel raccrocher >/dev/null 2>&1
attendre 10 "écho terminé : plus aucun canal dans le PBX" aucun_canal
