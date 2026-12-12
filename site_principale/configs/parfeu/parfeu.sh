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
iptables -A INPUT -i eth1.+ -p icmp -j ACCEPT #autorise les VLANs à pinguer leur passerelle (attendu par les tests de pc1_E1 et TelephoneSIP_E1)


#Autorise les VLANs à interroger les serveurs DNS
iptables -A FORWARD -i eth1.+ -d 10.1.40.4 -p udp --dport 53 -j ACCEPT
iptables -A FORWARD -i eth1.+ -d 10.1.40.4 -p tcp --dport 53 -j ACCEPT


#Autorise les VLANs 10 et 20 à consulter le serveur web

iptables -A FORWARD -i eth1.10 -d 10.1.40.7 -p tcp --dport 80 -j ACCEPT
iptables -A FORWARD -i eth1.20 -d 10.1.40.7 -p tcp --dport 80 -j ACCEPT

#Autorise la VoIP : les postes du VLAN 20 (softphone pc1, poste 102) et du VLAN 30 (téléphone SIP, poste 101)
#ne parlent qu'au standard (PBX 10.1.40.5, VLAN 40), jamais directement entre eux (direct_media=no dans pjsip.conf)
#   - signalisation SIP (INVITE, 200 OK, ACK...) : UDP 5060
#   - voix RTP : UDP 10000 à 20000 (plage définie dans configs/pbx/rtp.conf et dans la config de baresip)
#Les réponses (ESTABLISHED) passent déjà ; les règles "-s PBX -o poste" servent au PBX quand il appelle un poste en premier
for v in eth1.20 eth1.30 ; do
    iptables -A FORWARD -i $v -d 10.1.40.5 -p udp --dport 5060 -j ACCEPT
    iptables -A FORWARD -i $v -d 10.1.40.5 -p udp --dport 10000:20000 -j ACCEPT
    iptables -A FORWARD -s 10.1.40.5 -o $v -p udp --dport 5060 -j ACCEPT
    iptables -A FORWARD -s 10.1.40.5 -o $v -p udp --dport 10000:20000 -j ACCEPT
done

#Autorise les VLANs 10 et 20 à consulter internet (accès vers l'AS)

iptables -A FORWARD -i eth1.10 -o eth2 -j ACCEPT
iptables -A FORWARD -i eth1.20 -o eth2 -j ACCEPT

#Traduis les adresses privées vers la sorties
iptables -t nat -A POSTROUTING -s 10.1.10.0/24 -o eth2 -j MASQUERADE
iptables -t nat -A POSTROUTING -s 10.1.20.0/24 -o eth2 -j MASQUERADE

#Permet de pinguer 120.0.18.2 depuis l'AS
iptables -A INPUT -i eth2 -p icmp -j ACCEPT