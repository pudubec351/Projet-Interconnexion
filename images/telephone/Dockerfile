# Poste téléphonique SIP : baresip (client SIP en ligne de commande, sans carte son)
# Sert au téléphone IP (TelephoneSIP_E1, poste 101) et au softphone du PC (pc1_E1, poste 102).
FROM alpine-base
RUN apt-get update \
    && DEBIAN_FRONTEND=noninteractive apt-get install -y --no-install-recommends baresip-core \
    && rm -rf /var/lib/apt/lists/*
