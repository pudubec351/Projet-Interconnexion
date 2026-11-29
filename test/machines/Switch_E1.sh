# Tests du switch (étape 3) : bridge vlan-aware, trunk et ports d'accès

verifie_sortie "br0 existe et est UP" "UP" sur Switch_E1 ip -br link show br0
verifie_sortie "vlan_filtering activé sur br0" "^1$" sur Switch_E1 cat /sys/class/net/br0/bridge/vlan_filtering

# Trunk vers le routeur : les 4 VLANs, étiquetés (pas de PVID)
for v in 10 20 30 40; do
    verifie_sortie "trunk eth1 transporte le VLAN $v" "(^|[[:space:]])$v([[:space:]]|$)" sur Switch_E1 bridge vlan show dev eth1
done
verifie_absent "trunk eth1 sans VLAN 1" "(^|[[:space:]])1([[:space:]]|$)" sur Switch_E1 bridge vlan show dev eth1

# Ports d'accès : un seul VLAN, non étiqueté
verifie_sortie "eth2 (pc1) en accès VLAN 20" "20 PVID Egress Untagged" sur Switch_E1 bridge vlan show dev eth2
verifie_sortie "eth3 (téléphone) en accès VLAN 30" "30 PVID Egress Untagged" sur Switch_E1 bridge vlan show dev eth3
for p in eth4 eth5 eth6 eth7 eth8 eth9; do
    verifie_sortie "$p (serveur) en accès VLAN 40" "40 PVID Egress Untagged" sur Switch_E1 bridge vlan show dev $p
done
