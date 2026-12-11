set -e
# FAI du groupe 1 : 4 routeurs FRR, DNS du FAI, box + PC du particulier.
# Si le site principal tourne déjà, l'AS s'y raccorde (R-acc-ent eth3 <-> routeur_E1 eth2).

# Image à utiliser selon le rôle de la machine (images construites par ../images/build.sh)
image() {
    case "$1" in
        R-*)        echo alpine-frr ;;
        dns_*)      echo alpine-dns ;;
        box_*|pc_*) echo alpine-box ;;
        *)          echo alpine-base ;;
    esac
}

# Fichiers de configuration montés dans chaque machine (en lecture seule)
volumes() {
    case "$1" in
        R-acc-part) echo "-v $PWD/configs/frr/:/srv/frr:ro -v $PWD/configs/dhcp/:/srv/dhcp:ro" ;;
        R-*)        echo "-v $PWD/configs/frr/:/srv/frr:ro" ;;
        dns_*)      echo "-v $PWD/configs/dns/named.conf.options:/etc/bind/named.conf.options:ro -v $PWD/configs/dns/named.conf.local:/etc/bind/named.conf.local:ro -v $PWD/configs/dns/db.as1:/etc/bind/db.as1:ro" ;;
        box_*)      echo "-v $PWD/configs/dhcp/:/srv/dhcp:ro" ;;
    esac
}

# 1. Création des machines (sans réseau : on branche nous-mêmes les câbles)
for f in machines/*.sh; do
    n=$(basename "$f" .sh)
    docker run -d --name "$n" --hostname "$n" --network none --privileged $(volumes "$n") "$(image "$n")" sleep inf
done

# 2. Câbles
pid() { docker inspect -f '{{.State.Pid}}' "$1"; }

# Un câble = une paire veth, un bout dans chaque conteneur.
# La commande ip est lancée depuis un petit conteneur (--pid=host) plutôt qu'avec sudo :
# même résultat sous Linux, et ça marche aussi avec Docker Desktop (Windows).
cable() {
    docker run --rm --privileged --pid=host alpine-base \
        ip link add name "$2" netns "$(pid "$1")" type veth peer name "$4" netns "$(pid "$3")"
}

cable R-coeur    eth1  R-acc-part eth1     # 120.0.16.64/30
cable R-coeur    eth2  R-acc-ent  eth1     # 120.0.16.68/30
cable R-acc-part eth2  R-acc-ent  eth2     # 120.0.16.72/30 (le triangle)
cable R-coeur    eth3  R-bordure  eth1     # 120.0.16.76/30
cable R-coeur    eth4  dns_FAI    eth1     # 120.0.16.128/26 (services)
cable R-acc-part eth3  box_P1     eth1     # 120.0.17.0/24 (collecte)
cable box_P1     eth2  pc_P1      eth1     # 192.168.1.0/24 (LAN du particulier)

# Raccord avec le site principal, seulement s'il tourne déjà
RACCORD=0
if docker inspect routeur_E1 >/dev/null 2>&1; then
    cable R-acc-ent eth3 routeur_E1 eth2   # 120.0.18.0/30
    RACCORD=1
fi

# 3. Exécution du script de chaque machine (routeurs d'abord, clients DHCP en dernier)
config() { echo "== configuration de $1"; docker exec -i "$1" sh < "$2"; }

config R-coeur    machines/R-coeur.sh
config R-acc-part machines/R-acc-part.sh
config R-acc-ent  machines/R-acc-ent.sh
config R-bordure  machines/R-bordure.sh
config dns_FAI    machines/dns_FAI.sh
config box_P1     machines/box_P1.sh
config pc_P1      machines/pc_P1.sh

# Côté entreprise du raccord : adresse WAN de routeur_E1 et sa route par défaut vers l'AS
if [ "$RACCORD" = 1 ]; then
    echo "== raccord de routeur_E1"
    docker exec routeur_E1 sh -c "ip link set eth2 up && ip addr add 120.0.18.2/30 dev eth2 && ip route add default via 120.0.18.1"
fi

echo "== AS démarré. OSPF met environ 45 s à converger avant que tout se joigne."
