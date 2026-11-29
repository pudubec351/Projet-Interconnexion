# Tests du serveur web (étape 4) : nginx, site public

adresse Serveur_web_E1 eth1 10.1.40.7/24
verifie_sortie "passerelle 10.1.40.1" "default via 10.1.40.1" sur Serveur_web_E1 ip route
verifie "configuration nginx valide (nginx -t)" sur Serveur_web_E1 nginx -t
processus Serveur_web_E1 nginx
verifie_sortie "sert la page en local (port 80)" "Ent1" sur Serveur_web_E1 curl -s -m 3 http://127.0.0.1
