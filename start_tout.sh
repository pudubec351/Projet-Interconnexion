set -e
# Lance tout le lab dans le bon ordre : le site principal d'abord,
# puis l'AS, qui se raccorde à routeur_E1 (R-acc-ent eth3 <-> routeur_E1 eth2).
cd "$(dirname "$0")"
(cd site_principale && bash start.sh)
(cd AS && bash start.sh)