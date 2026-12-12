set -e
ip link set eth1 up
ip addr add 10.1.40.5/24 dev eth1
ip route add default via 10.1.40.1
echo "nameserver 10.1.40.4" > /etc/resolv.conf   # DNS du lab (celui de Docker est injoignable)
echo "10.1.40.5 $(hostname)" >> /etc/hosts   # Asterisk cherche l adresse de son propre nom

# Configuration du standard : copiée depuis le dossier monté en lecture seule (/srv/pbx)
cp /srv/pbx/pjsip.conf /srv/pbx/extensions.conf /srv/pbx/rtp.conf /etc/asterisk/
chown asterisk:asterisk /etc/asterisk/pjsip.conf /etc/asterisk/extensions.conf /etc/asterisk/rtp.conf

# Dossier de la socket de contrôle (utilisée par "asterisk -rx" et "asterisk -r")
mkdir -p /var/run/asterisk
chown asterisk:asterisk /var/run/asterisk

# Démarrage du standard (se met en arrière-plan tout seul)
ulimit -n 4096 2>/dev/null || true   # Évite qu'Asterisk ne parcoure des millions de descripteurs sous Docker
asterisk -U asterisk -G asterisk </dev/null

# Attend qu'Asterisk soit prêt (30 s au maximum) : les postes vont s'enregistrer juste après
for i in $(seq 1 60); do
    asterisk -rx "core waitfullybooted" </dev/null >/dev/null 2>&1 && break
    sleep 0.5
done
asterisk -rx "core waitfullybooted" </dev/null >/dev/null 2>&1 || echo "pbx_E1 : Asterisk n'a pas démarré correctement (voir /var/log/asterisk/)"
