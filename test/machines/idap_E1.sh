# Tests de l'annuaire LDAP (étape 5) : OpenLDAP, base dc=sw1,dc=as1

adresse idap_E1 eth1 10.1.40.3/24
verifie_sortie "passerelle 10.1.40.1" "default via 10.1.40.1" sur idap_E1 ip route
processus idap_E1 slapd

verifie_sortie "connexion admin (cn=admin)" "cn=admin,dc=sw1,dc=as1" \
    sur idap_E1 ldapwhoami -x -H ldap://localhost -D cn=admin,dc=sw1,dc=as1 -w adminldap

for u in alex bob alice ugo vincent louis laura marion; do
    verifie_sortie "utilisateur $u présent" "uid=$u,ou=people" \
        sur idap_E1 ldapsearch -x -LLL -H ldap://localhost -b ou=people,dc=sw1,dc=as1 "(uid=$u)" dn
done
for g in emploiees admins; do
    verifie_sortie "groupe $g présent" "cn=$g,ou=groups" \
        sur idap_E1 ldapsearch -x -LLL -H ldap://localhost -b ou=groups,dc=sw1,dc=as1 "(cn=$g)" dn
done

# Authentification d'un utilisateur avec son propre mot de passe (ce que fera OpenVPN, étape 7)
verifie_sortie "authentification de alex" "uid=alex" \
    sur idap_E1 ldapwhoami -x -H ldap://localhost -D uid=alex,ou=people,dc=sw1,dc=as1 -w alex67

for g in emploiees admins vpn; do
    verifie_sortie "groupe $g présent" "cn=$g,ou=groups" \
        sur idap_E1 ldapsearch -x -LLL -H ldap://localhost -b ou=groups,dc=sw1,dc=as1 "(cn=$g)" dn
done

verifie_sortie "alice est membre de admins" "member: uid=alice" \
    sur idap_E1 ldapsearch -x -LLL -H ldap://localhost -b cn=admins,ou=groups,dc=sw1,dc=as1 member

verifie_sortie "compte de service lecteur" "cn=lecteur" \
    sur idap_E1 ldapwhoami -x -H ldap://localhost -D cn=lecteur,dc=sw1,dc=as1 -w lecteur2026

verifie_absent "un mauvais mot de passe est refusé" "^dn:" \
    sur idap_E1 ldapwhoami -x -H ldap://localhost -D uid=alex,ou=people,dc=sw1,dc=as1 -w faux

verifie_absent "anonyme ne peut pas lire userPassword" "userPassword" \
    sur idap_E1 ldapsearch -x -LLL -H ldap://localhost -b ou=people,dc=sw1,dc=as1 "(uid=alex)" userPassword