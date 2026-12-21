# Home Assistant-add-on voor de Kalmwacht-agent

Meet je Home Assistant-installatie (versies, updates, gezondheid van de Supervisor, schijf en meer, alleen lezen) en
stuurt de cijfers naar je eigen Kalmwacht-monitoring. De agent luistert op geen enkele poort.

## Installeren

1. Home Assistant: Instellingen, Add-ons (apps), Add-on store, menu rechtsboven, Repositories.
2. Voeg het adres van deze repository toe.
3. Installeer **Kalmwacht-agent**, vul het adres van je monitoring en de inschrijfsleutel in en start hem.
4. Zet **Automatisch bijwerken** aan, dan volgt hij elke nieuwe versie zelf.

Werkt op `amd64` en `aarch64`.

## Opbouw (voor wie meekijkt)

- `repository.yaml`: maakt van deze map een add-on-repository.
- `kalmwacht/`: de add-on zelf (`config.yaml`, `build.yaml`, `Dockerfile`, `run.sh`, `DOCS.md`, `CHANGELOG.md`).
- Het image staat per architectuur op ghcr.io (`kalmwacht-ha-addon-amd64` en `-aarch64`) met de add-onversie als tag.
  Het wordt automatisch gebouwd bij elke nieuwe agentversie; pas daarna komt de nieuwe versie in deze repository.
