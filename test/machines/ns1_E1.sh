# Tests du serveur DNS (étape 4) : BIND9, zone sw1.as1

adresse ns1_E1 eth1 10.1.40.4/24
verifie_sortie "passerelle 10.1.40.1" "default via 10.1.40.1" sur ns1_E1 ip route
verifie "configuration BIND valide (named-checkconf)" sur ns1_E1 named-checkconf
verifie "zone sw1.as1 valide (named-checkzone)" sur ns1_E1 named-checkzone sw1.as1 /etc/bind/db.sw1.as1
processus ns1_E1 named

verifie_sortie "résout ns1.sw1.as1 -> 10.1.40.4" "^10\.1\.40\.4$" sur ns1_E1 dig +short @127.0.0.1 ns1.sw1.as1
verifie_sortie "résout www.sw1.as1 -> 10.1.40.7" "^10\.1\.40\.7$" sur ns1_E1 dig +short @127.0.0.1 www.sw1.as1
verifie_sortie "résout pbx.sw1.as1 -> 10.1.40.5" "^10\.1\.40\.5$" sur ns1_E1 dig +short @127.0.0.1 pbx.sw1.as1
