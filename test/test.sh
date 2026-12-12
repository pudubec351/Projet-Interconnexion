#!/bin/bash
# Test de non-régression du site principal.
# Démarre le lab, lance les tests de chaque machine, affiche un bilan puis arrête le lab.
# But : après chaque modification du projet, vérifier que tout ce qui marchait avant marche encore.
#
# Utilisation (depuis n'importe où, en root comme start.sh) :
#   bash test/test.sh                     démarre, teste toutes les machines, arrête
#   bash test/test.sh pc1_E1 ns1_E1       ne teste que ces machines
#   GARDER=1 bash test/test.sh            laisse le lab allumé à la fin (pour déboguer)
#   SANS_DEMARRAGE=1 bash test/test.sh    teste le lab déjà lancé, sans le redémarrer

ICI=$(cd "$(dirname "$0")" && pwd)
SITE="$ICI/../site_principale"
JOURNAL="$ICI/start.log"

source "$ICI/lib.sh"

# Ordre des tests : de la couche basse (switch) vers les clients
ORDRE="Switch_E1 routeur_E1 dhcp_E1 ns1_E1 idap_E1 Serveur_web_E1 pbx_E1 pc1_E1 TelephoneSIP_E1"
MACHINES=${*:-$ORDRE}

arreter() {
    echo "== Arrêt du lab"
    (cd "$SITE" && bash stop.sh >/dev/null 2>&1) || true
}

# 1. Démarrage propre (on supprime d'abord un éventuel lab resté allumé)
if [ -z "$SANS_DEMARRAGE" ]; then
    arreter
    echo "== Démarrage du lab (détails dans $JOURNAL)"
    if ! (cd "$SITE" && bash start.sh) >"$JOURNAL" 2>&1; then
        echo "  [ECHEC]  start.sh s'est arrêté en erreur. Fin du journal :"
        tail -n 15 "$JOURNAL" | sed 's/^/           /'
        [ -z "$GARDER" ] && arreter
        exit 1
    fi
    sleep 2   # laisse le temps aux démons (named, slapd, nginx) d'être prêts
fi

[ -z "$GARDER" ] && [ -z "$SANS_DEMARRAGE" ] && trap arreter EXIT

# 2. Tests machine par machine
for m in $MACHINES; do
    f="$ICI/machines/$m.sh"
    if [ ! -f "$f" ]; then
        echo; echo "== $m : pas de fichier de test ($f)"
        continue
    fi
    echo; echo "== $m"
    if ! docker inspect -f '{{.State.Running}}' "$m" 2>/dev/null | grep -q true; then
        echec "le conteneur $m ne tourne pas"
        continue
    fi
    source "$f"
done

# 3. Bilan (le code de retour vaut 1 s'il y a au moins un échec)
echo
echo "== Bilan : $nb_ok test(s) OK, $nb_ko échec(s)"
[ "$nb_ko" -eq 0 ]
