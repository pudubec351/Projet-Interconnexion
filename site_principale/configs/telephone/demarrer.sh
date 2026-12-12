#!/bin/sh
# Démarre le poste SIP (baresip) d'une extension :  sh /srv/telephone/demarrer.sh 101
# Appelé par machines/TelephoneSIP_E1.sh (101) et machines/pc1_E1.sh (102), une fois l'adresse IP obtenue.
EXT=$1
[ -f "/srv/telephone/accounts.$EXT" ] || { echo "demarrer.sh : pas de compte pour le poste '$EXT'" >&2; exit 1; }

mkdir -p /root/.baresip

# Le dossier des modules de baresip dépend de la distribution (/usr/lib/baresip/modules ou /usr/lib/<arch>/baresip/modules) :
# on le repère grâce au module g711 et on l'écrit dans la configuration copiée
G711=$(find /usr/lib -path '*/baresip/modules/g711.so' 2>/dev/null | head -n 1)
MODULES=/usr/lib/baresip/modules
[ -n "$G711" ] && MODULES=$(dirname "$G711")
sed "s|^module_path .*|module_path             $MODULES|" /srv/telephone/config > /root/.baresip/config

cp "/srv/telephone/accounts.$EXT" /root/.baresip/accounts
install -m 755 /srv/telephone/tel /usr/local/bin/tel

# baresip en arrière-plan, détaché du terminal ; stdin vide pour ne rien avaler du script appelant
setsid baresip -f /root/.baresip </dev/null >/var/log/baresip.log 2>&1 &

# Attend l'enregistrement auprès du PBX (10 s au maximum), sans jamais faire échouer le démarrage
tel attendre 10 >/dev/null 2>&1 || echo "poste $EXT : pas encore enregistré auprès du PBX (voir /var/log/baresip.log)"
exit 0
