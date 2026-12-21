#!/usr/bin/with-contenv bashio
# Schrijft de instellingen van de add-on naar het configbestand van de agent en start hem.
# Geen zelfupdate: zonder update_sleutel in het bestand werkt de agent nooit zichzelf bij; een nieuwe
# agentversie komt als nieuwe add-on-versie.
set -euo pipefail

DRAAIER="$(bashio::config 'draaier')"
SLEUTEL="$(bashio::config 'inschrijfsleutel')"
RITME="$(bashio::config 'ritme_s')"

if [ -z "${DRAAIER}" ] || [ -z "${SLEUTEL}" ]; then
  bashio::log.fatal "Vul bij Configuratie het adres van de monitoring (draaier) en de inschrijfsleutel in."
  exit 1
fi

umask 0077
mkdir -p /data/agent
# De sleutel komt alleen in het bestand, nooit in het logboek.
cat > /data/agent.conf <<CONF
draaier=${DRAAIER}
inschrijfsleutel=${SLEUTEL}
ritme_s=${RITME}
map=/data/agent
docker_socket=
home_assistant=ja
CONF

# Netwerkchecks (optioneel): per regel Naam|soort|doel, soort tcp, dns of http. Het doel komt alleen in het
# configbestand, nooit in het logboek. Nieuwe regels en CR worden verwijderd.
if bashio::config.has_value 'bereikbaarheid'; then
  # || [ -n ]: bashio geeft de laatste regel zonder einde-regel; zonder dit slaat read hem over
  while IFS= read -r regel || [ -n "${regel}" ]; do
    regel="$(printf '%s' "${regel}" | tr -d '\r\n')"
    if [ -n "${regel}" ]; then printf 'bereik=%s\n' "${regel}" >> /data/agent.conf; fi
  done < <(bashio::config 'bereikbaarheid')
fi

bashio::log.info "Kalmwacht-agent start, meldt zich bij ${DRAAIER}."
exec /usr/local/bin/kalmwacht-agent -config /data/agent.conf
