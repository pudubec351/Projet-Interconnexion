# Fonctions communes aux tests (chargées par test.sh avec "source")
# Chaque test affiche [OK] ou [ECHEC] et met à jour les compteurs.

nb_ok=0
nb_ko=0

ok()    { echo "  [OK]     $1"; nb_ok=$((nb_ok + 1)); }
echec() { echo "  [ECHEC]  $1"; nb_ko=$((nb_ko + 1)); }

# Exécute une commande dans une machine du lab
sur() { docker exec "$@"; }

# Attendu : la commande réussit (code de retour 0)
#   verifie "description" commande...
verifie() {
    local desc=$1; shift
    if "$@" >/dev/null 2>&1; then ok "$desc"; else echec "$desc"; fi
}

# Attendu : la sortie de la commande contient le motif (expression régulière grep -E)
#   verifie_sortie "description" "motif" commande...
verifie_sortie() {
    local desc=$1 motif=$2; shift 2
    local sortie
    sortie=$("$@" 2>&1)
    if grep -Eq -- "$motif" <<<"$sortie"; then
        ok "$desc"
    else
        echec "$desc"
        echo "           attendu : $motif"
        echo "           obtenu  : $(head -c 200 <<<"$sortie" | tr '\n' ' ')"
    fi
}

# Attendu : la sortie de la commande NE contient PAS le motif
verifie_absent() {
    local desc=$1 motif=$2; shift 2
    if "$@" 2>&1 | grep -Eq -- "$motif"; then echec "$desc"; else ok "$desc"; fi
}

# Attendu : une connexion TCP est OUVERTE (service joignable à travers le réseau)
#   tcp_ouvert machine ip port "description"
tcp_ouvert() {
    verifie "$4" sur "$1" timeout 3 bash -c "</dev/tcp/$2/$3"
}

# Attendu : une connexion TCP est BLOQUÉE par le pare-feu (DROP silencieux).
# On exige un timeout (code 124) : un refus immédiat ("connection refused")
# voudrait dire que le paquet est passé et que le service est simplement absent.
#   tcp_bloque machine ip port "description"
tcp_bloque() {
    sur "$1" timeout 3 bash -c "</dev/tcp/$2/$3" >/dev/null 2>&1
    case $? in
        124) ok "$4" ;;
        0)   echec "$4 (connexion acceptée : le pare-feu laisse passer)" ;;
        *)   echec "$4 (refus immédiat et non DROP : le paquet a traversé le pare-feu)" ;;
    esac
}

# Attendu : un processus (démon) tourne dans la machine
#   processus machine nom
processus() {
    verifie "le démon $2 tourne" sur "$1" pgrep -x "$2"
}

# Attendu : l'interface porte l'adresse donnée
#   adresse machine interface ip/masque
adresse() {
    verifie_sortie "$2 porte l'adresse $3" "$3" sur "$1" ip -4 -br addr show "$2"
}
