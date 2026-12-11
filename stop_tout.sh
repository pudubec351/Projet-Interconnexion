# Arrête tout le lab (l'AS d'abord, puis le site principal)
cd "$(dirname "$0")"
(cd AS && bash stop.sh)
(cd site_principale && bash stop.sh)