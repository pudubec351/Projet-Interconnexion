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

# Attendu : la commande finit par réussir dans le délai donné (démons qui mettent un peu de temps :
# enregistrement SIP, appel qui s'établit...). On réessaie toutes les 0,5 s.
#   attendre secondes "description" commande...
attendre() {
    local delai=$1 desc=$2 i; shift 2
    for i in $(seq 1 $((delai * 2))); do
        if "$@" >/dev/null 2>&1; then ok "$desc"; return 0; fi
        sleep 0.5
    done
    echec "$desc (pas obtenu en ${delai} s)"
    return 1
}

# ---------------------------------------------------------------- Téléphonie (étape 6)

# Nombre de canaux "Up" dans le PBX : 2 par appel établi (un côté par poste)
canaux_up() { docker exec pbx_E1 asterisk -rx "core show channels concise" 2>/dev/null | grep -c '!Up!'; }

# Réussit s'il y a au moins N canaux "Up" dans le PBX
#   canaux_up_au_moins N
canaux_up_au_moins() { [ "$(canaux_up)" -ge "$1" ]; }

# Réussit s'il n'y a plus aucun canal dans le PBX (tous les appels sont terminés)
aucun_canal() { [ "$(docker exec pbx_E1 asterisk -rx "core show channels concise" 2>/dev/null | grep -c .)" -eq 0 ]; }

# Réussit si le PBX a un canal en cours dans l'application donnée (ex : Echo, Milliwatt)
#   canal_application Echo
canal_application() { docker exec pbx_E1 asterisk -rx "core show channels concise" 2>/dev/null | grep -q "!$1!"; }

# Réussit si 5 paquets de voix (RTP) venant du PBX arrivent jusqu'à ce poste (vus sur son interface eth1)
#   voix_recue machine
voix_recue() {
    [ "$(docker exec "$1" timeout 5 tcpdump -ni eth1 -c 5 'src host 10.1.40.5 and udp and not port 5060' 2>&1 | grep -c ' IP ')" -ge 5 ]
}

# Attendu : la voix (RTP) vue par le PBX porte le marquage DSCP EF (46, soit 0xb8 dans l'octet ToS d'IP).
# Le filtre BPF "ip[1] & 0xfc = 0xb8" ne garde que les paquets EF : on en attend 10 sur 10 captés.
#   voix_ef "filtre tcpdump de la source" "description"
voix_ef() {
    local n
    n=$(docker exec pbx_E1 timeout 5 tcpdump -ni eth1 -c 10 "$1 and udp and not port 5060 and ip[1] & 0xfc = 0xb8" 2>&1 | grep -c ' IP ')
    if [ "$n" -ge 10 ]; then ok "$2"; else echec "$2 ($n paquets EF vus, 10 attendus)"; fi
}
