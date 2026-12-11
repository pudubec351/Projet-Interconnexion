set -e



#supprime les anciennes règles
iptables -F 
iptables -t nat -F 

#Rappel : "refuse" tout puis accepte 
#Commence par refuser toutes les entrées/ce qui traverse et accept les sorties
iptables -P FORWARD DROP
iptables -P INPUT   DROP
iptables -P OUTPUT  ACCEPT

#Autorisation des réponses aux connexions déjà ouvertes
iptables -A FORWARD -m state --state ESTABLISHED,RELATED -j ACCEPT
iptables -A INPUT -m state --state ESTABLISHED,RELATED -j ACCEPT

#autorise le trffic interne de la machine, d'où l'interface lo
iptables -A INPUT -i lo -j ACCEPT


iptables -A FORWARD -p icmp -j ACCEPT # autorise le traffic icmp
iptables -A INPUT -i eth1.+ -p udp --dport 67 -j ACCEPT #autorise le routeur recevoir les paquets pour le relai du protocole dhcp


#Autorise les VLANs à interroger les serveurs DNS
iptables -A FORWARD -i eth1.+ -d 10.1.40.4 -p udp --dport 53 -j ACCEPT
iptables -A FORWARD -i eth1.+ -d 10.1.40.4 -p tcp --dport 53 -j ACCEPT


#Autorise les VLANs 10 et 20 à consulter le serveur web

iptables -A FORWARD -i eth1.10 -d 10.1.40.7 -p tcp --dport 80 -j ACCEPT
iptables -A FORWARD -i eth1.20 -d 10.1.40.7 -p tcp --dport 80 -j ACCEPT

#Autorise la VLANs 30 à communiquer pour le VOip
#à faire plus tard

#Autorise les VLANs 10 et 20 à consulter internet (accès vers l'AS)

iptables -A FORWARD -i eth1.10 -o eth2 -j ACCEPT
iptables -A FORWARD -i eth1.20 -o eth2 -j ACCEPT

#Traduis les adresses privées vers la sorties
iptables -t nat -A POSTROUTING -s 10.1.10.0/24 -o eth2 -j MASQUERADE
iptables -t nat -A POSTROUTING -s 10.1.20.0/24 -o eth2 -j MASQUERADE

#Permet de pinguer 120.0.18.2 depuis l'AS
iptables -A INPUT -i eth2 -p icmp -j ACCEPT