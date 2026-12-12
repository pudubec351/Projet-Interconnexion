set -e
ip link set eth1 up
ip addr add 10.1.40.3/24 dev eth1
ip route add default via 10.1.40.1

# Préparation et démarrage du serveur d'annuaire
ulimit -n 1024   # Évite que slapd ne sature la RAM sous Docker
mkdir -p /run/slapd && chown openldap:openldap /run/slapd
slapd -h "ldap:/// ldapi:///" -u openldap -g openldap   # Lance le démon en arrière-plan

# Attend que slapd réponde (plus fiable qu'un sleep fixe, surtout sous Docker Desktop / Mac)
for i in $(seq 1 30); do
    ldapsearch -x -H ldap://localhost -b "" -s base namingContexts >/dev/null 2>&1 && break
    sleep 0.5
done

# Importe la structure de l'annuaire : comptes de service, utilisateurs, groupes
# (la racine dc=sw1,dc=as1 et cn=admin existent déjà, créés par l'image alpine-ldap)
ldapadd -x -H ldap://localhost \
        -D cn=admin,dc=sw1,dc=as1 -w adminldap \
        -f /srv/ldap/base.ldif
