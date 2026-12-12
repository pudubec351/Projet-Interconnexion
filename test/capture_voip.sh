#!/bin/bash
# Capture un appel VoIP 101 -> 102 pour l'ouvrir dans Wireshark (menu Téléphonie > Appels VoIP).
# La capture est faite sur le PBX (eth1) : elle contient la signalisation SIP (INVITE, 100 Trying,
# 180 Ringing, 200 OK, ACK, BYE) et la voix RTP des deux côtés de l'appel.
#
# Utilisation (le lab doit être démarré avec start.sh) :
#   bash test/capture_voip.sh                  appel de 10 s, capture dans test/appel_voip.pcap
#   bash test/capture_voip.sh mon.pcap 20      autre fichier, appel de 20 s

ICI=$(cd "$(dirname "$0")" && pwd)
SORTIE=${1:-$ICI/appel_voip.pcap}
DUREE=${2:-10}

for m in pbx_E1 TelephoneSIP_E1 pc1_E1; do
    docker inspect -f '{{.State.Running}}' "$m" 2>/dev/null | grep -q true || { echo "Le conteneur $m ne tourne pas : lance d'abord start.sh"; exit 1; }
done
docker exec TelephoneSIP_E1 tel enregistre || { echo "Le poste 101 n'est pas enregistré auprès du PBX (docker exec TelephoneSIP_E1 tel etat)"; exit 1; }

echo "== 1. Démarrage de la capture sur le PBX (SIP : UDP 5060, voix : UDP 10000-20000)"
docker exec pbx_E1 rm -f /tmp/appel_voip.pcap
docker exec -d pbx_E1 timeout -s INT $((DUREE + 20)) tcpdump -ni eth1 -U -w /tmp/appel_voip.pcap 'udp port 5060 or udp portrange 10000-20000'
sleep 2

echo "== 2. Appel 101 -> 102 pendant $DUREE s"
docker exec TelephoneSIP_E1 tel appeler 102
sleep "$DUREE"
docker exec TelephoneSIP_E1 tel raccrocher
sleep 2

echo "== 3. Arrêt de la capture et copie du fichier"
docker exec pbx_E1 pkill -INT -x tcpdump
sleep 1
docker cp pbx_E1:/tmp/appel_voip.pcap "$SORTIE"

echo
echo "== Messages SIP de l'appel (heure, expéditeur -> destinataire, message), vus par le PBX"
docker exec pbx_E1 tcpdump -nr /tmp/appel_voip.pcap 'udp port 5060' 2>/dev/null \
    | sed -E 's/^([0-9:]+)\.[0-9]+ IP ([0-9.]+)\.[0-9]+ > ([0-9.]+)\.[0-9]+: SIP: /\1  \2 -> \3  /; s/ SIP\/2\.0$//'

echo
echo "== Capture enregistrée : $SORTIE"
echo "Dans Wireshark : ouvrir ce fichier, puis"
echo "  - menu Téléphonie > Appels VoIP : l'appel 101 -> 102 apparaît ; bouton « Flow Sequence » = diagramme INVITE / 200 OK / ACK / BYE"
echo "  - menu Téléphonie > Flux RTP : les flux de voix (paquets, perte, gigue)"
echo "  - filtre d'affichage  ip.dsfield.dscp == 46  : la voix marquée DSCP EF (46)"
echo "  - filtre d'affichage  sip  : toute la signalisation"
