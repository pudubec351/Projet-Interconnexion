# Tests du téléphone SIP (VLAN 30) : DHCP via le relais, DNS, et isolement par le pare-feu

# Adressage automatique (étape 4)
verifie_sortie "adresse obtenue par DHCP dans le VLAN 30" "10\.1\.30\.1[0-9]{2}/24" sur TelephoneSIP_E1 ip -4 -br addr show eth1
verifie_sortie "passerelle reçue : 10.1.30.1" "default via 10.1.30.1" sur TelephoneSIP_E1 ip route

# Flux autorisés
verifie "ping de la passerelle" sur TelephoneSIP_E1 ping -c1 -W2 10.1.30.1
verifie_sortie "DNS vers ns1" "^10\.1\.40\.7$" sur TelephoneSIP_E1 dig +short @10.1.40.4 www.sw1.as1

# Flux bloqués : un téléphone ne parle qu'au DNS et au pbx (SIP/RTP en UDP seulement)
tcp_bloque TelephoneSIP_E1 10.1.40.7 80  "web (80) bloqué depuis le VLAN 30"
tcp_bloque TelephoneSIP_E1 10.1.40.3 389 "LDAP (389) bloqué depuis le VLAN 30"
tcp_bloque TelephoneSIP_E1 10.1.40.5 5060 "SIP en TCP (5060) bloqué : seul l'UDP est autorisé vers le PBX"

# ---------------------------------------------------------------- Étape 6 : téléphonie (poste 101)
verifie "ping du PBX 10.1.40.5 à travers le routeur" sur TelephoneSIP_E1 ping -c1 -W2 10.1.40.5
processus TelephoneSIP_E1 baresip
attendre 20 "le poste 101 est enregistré auprès du PBX (REGISTER / 200 OK)" sur TelephoneSIP_E1 tel enregistre

# Appel 101 -> 102 : le téléphone (VLAN 30) appelle le softphone de pc1 (VLAN 20), la voix passe par le PBX (VLAN 40)
sur TelephoneSIP_E1 tel appeler 102 >/dev/null 2>&1
attendre 10 "appel 101 -> 102 établi (INVITE, 200 OK, ACK : 2 canaux Up dans le PBX)" canaux_up_au_moins 2
sleep 1   # laisse la voix s'installer (RTP)
verifie "la voix du PBX arrive jusqu'au téléphone 101 (RTP à travers le pare-feu)" voix_recue TelephoneSIP_E1
verifie "la voix du PBX arrive jusqu'au softphone 102 (RTP à travers le pare-feu)" voix_recue pc1_E1
voix_ef "src net 10.1.30.0/24" "voix du téléphone 101 (VLAN 30) marquée DSCP EF"
voix_ef "src net 10.1.20.0/24" "voix du softphone 102 (VLAN 20) marquée DSCP EF"
voix_ef "src host 10.1.40.5"   "voix du PBX vers les postes marquée DSCP EF"
sur TelephoneSIP_E1 tel raccrocher >/dev/null 2>&1
attendre 10 "appel terminé (BYE) : plus aucun canal dans le PBX" aucun_canal
