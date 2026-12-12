# Tests du standard téléphonique (étape 6) : Asterisk / PJSIP sur pbx_E1 (VLAN 40)

adresse pbx_E1 eth1 10.1.40.5/24
verifie_sortie "passerelle 10.1.40.1" "default via 10.1.40.1" sur pbx_E1 ip route
processus pbx_E1 asterisk
verifie_sortie "SIP : le PBX écoute en UDP sur le port 5060" "0\.0\.0\.0:5060" sur pbx_E1 ss -lun

# Plan de numérotation : postes 1XX (site principal) et 2XX (site secondaire), tests 600 (écho) et 601
verifie_sortie "plan de numérotation : les postes 1XX et 2XX sont routés" "_\[12\]XX" sur pbx_E1 asterisk -rx "dialplan show interne"
verifie_sortie "plan de numérotation : 600 = test d'écho" "Echo" sur pbx_E1 asterisk -rx "dialplan show 600@interne"

# Comptes SIP déclarés dans pjsip.conf : 101 (téléphone), 102 (softphone), 150 (domicile, étape 7), 201 (site secondaire, étape 10)
for p in 101 102 150 201; do
    verifie_sortie "le poste $p est déclaré dans PJSIP" "Endpoint: +$p/$p" sur pbx_E1 asterisk -rx "pjsip show endpoints"
done

# Les postes présents dans le lab se sont enregistrés (REGISTER) et répondent au PBX (OPTIONS) : état "Avail"
for p in 101 102; do
    attendre 30 "le poste $p est enregistré et joignable (pjsip show contacts : Avail)" \
        sur pbx_E1 sh -c "asterisk -rx 'pjsip show contacts' | grep -Eq 'Contact: +$p/.*Avail'"
done

verifie_sortie "voix : plage RTP 10000-20000" "Port start: +10000" sur pbx_E1 asterisk -rx "rtp show settings"
verifie_sortie "voix : plage RTP 10000-20000" "Port end: +20000" sur pbx_E1 asterisk -rx "rtp show settings"
