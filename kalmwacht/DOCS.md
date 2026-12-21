# Kalmwacht-agent

Deze add-on meet je Home Assistant-installatie en stuurt de cijfers naar je eigen Kalmwacht-monitoring. De agent
luistert op geen enkele poort: hij belt alleen zelf naar je monitoring.

## Instellen

1. Vul het **adres van je monitoring** in (`draaier`), bijvoorbeeld `https://monitoring.voorbeeld.nl`.
2. Vul de **inschrijfsleutel** in die je monitoring je gaf.
3. Start de add-on. Daarna staat de machine bij Nieuw gevonden in je monitoring; je keurt hem daar eerst goed.

`ritme_s` is het aantal seconden tussen twee metingen (15 tot 3600, standaard 60).

## Wat de add-on mag

- Geen toegang tot het netwerk van de host, geen extra rechten, een eigen AppArmor-profiel.
- Alleen de Supervisor-API met de standaardrol (lezen). Geen toegang tot de Home Assistant-API.
- Er gaan alleen getallen, namen en standen naar je monitoring, nooit logregels of instellingen.

## Updates

De agent werkt zichzelf in deze add-on niet bij. Een nieuwe agentversie komt als nieuwe add-on-versie.
