set -e
# Arrête et supprime toutes les machines de l'AS (les câbles disparaissent avec elles)
for f in machines/*.sh; do
    n=$(basename "$f" .sh)
    docker rm -f "$n" 2>/dev/null && echo "== $n supprimé"
done
