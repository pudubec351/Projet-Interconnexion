# Tests du routeur / pare-feu (étapes 3 et 4) : sous-interfaces VLAN, relais DHCP, iptables
# Les tests de flux à travers le pare-feu sont dans les fichiers des clients (pc1_E1, TelephoneSIP_E1).

verifie_sortie "routage activé (ip_forward = 1)" "^1$" sur routeur_E1 sysctl -n net.ipv4.ip_forward

adresse routeur_E1 eth1.10 10.1.10.1/24
adresse routeur_E1 eth1.20 10.1.20.1/24
adresse routeur_E1 eth1.30 10.1.30.1/24
adresse routeur_E1 eth1.40 10.1.40.1/24

processus routeur_E1 dhcrelay
verifie "joint le serveur DHCP (10.1.40.2)" sur routeur_E1 ping -c1 -W2 10.1.40.2

# Pare-feu : politiques par défaut (liste blanche, TP5)
verifie_sortie "policy INPUT DROP"   "^-P INPUT DROP"   sur routeur_E1 iptables -S INPUT
verifie_sortie "policy FORWARD DROP" "^-P FORWARD DROP" sur routeur_E1 iptables -S FORWARD

# La règle des connexions établies doit être la 1re de chaque chaîne (ligne 2 après la policy)
verifie_sortie "INPUT : ESTABLISHED en 1re règle"   "ESTABLISHED" bash -c "docker exec routeur_E1 iptables -S INPUT | sed -n 2p"
verifie_sortie "FORWARD : ESTABLISHED en 1re règle" "ESTABLISHED" bash -c "docker exec routeur_E1 iptables -S FORWARD | sed -n 2p"

verifie_sortie "INPUT : relais DHCP autorisé (UDP 67)" "-A INPUT .*-p udp .*--dport 67 -j ACCEPT" sur routeur_E1 iptables -S INPUT
