# Kalmwacht-agent: wijzigingen

Per versie een kop `## <versie>` (gelijk aan `versie=` in agent/VERSIE). De release-workflow zet de tekst onder die kop in de release; de draaier toont hem bij Nieuwe agentversie.

## 0.2.13

- Home Assistant-add-on: de laatste regel van `bereikbaarheid` werd bij het opstarten overgeslagen, zodat bij twee of meer regels de laatste nooit gecontroleerd werd. Opgelost. De agent schrijft nu bij het starten hoeveel bereik-controles actief zijn (alleen het aantal, nooit het adres), zodat een ontbrekende regel meteen in het log opvalt.

## 0.2.12

- Netwerkchecks: met een of meer regels `bereik=naam|soort|doel` in de config controleert de agent elke minuut zelf of iets in het eigen netwerk bereikbaar is: `tcp` (host:poort), `dns` (server, of server#naam) of `http` (een webadres). Hooguit 20 regels. De controles lopen op de achtergrond, dus een trage of dode bestemming houdt de meting nooit op. Er gaan alleen de naam, de uitslag, de duur en een korte vaste reden (zoals time-out of geweigerd) naar de draaier, nooit het adres. Na drie mislukte rondes achter elkaar meldt de draaier dat het niet bereikbaar is vanaf deze machine. In de Home Assistant-add-on vul je ze in bij Configuratie, onder bereikbaarheid. Zonder regels verandert er niets.

## 0.2.11

- Home Assistant (add-on): met `home_assistant=ja` in de config leest de agent elke vijf minuten de Supervisor-API (alleen lezen, standaardrol: `/core/info`, `/supervisor/info`, `/os/info`, `/host/info`, `/info`) en stuurt de versies van Core, Supervisor en OS, of er updates zijn, of de Supervisor gezond en ondersteund is en de schijf van de host mee in het blok `ha`. Het token (`SUPERVISOR_TOKEN`) gaat nooit mee. Daarbij ook: de meldingen en adviezen van de Supervisor (alleen de vaste codes, zoals `no_current_backup`), onveilige of niet-ondersteunde redenen, verbruik van Core en Supervisor, slijtage van de schijf van de host, of de klok van de host klopt, of host en Supervisor internet hebben en sinds wanneer de host aan staat. De stand wordt op de achtergrond ververst, zodat een trage Supervisor de meting nooit ophoudt. Een ontbrekend of onbekend veld wordt onbekend, geen fout. Zonder die instelling verandert er niets.

## 0.2.10

- Bekende bronnen voor de loginmelding: de draaier kan een lijst adressen of netwerken meesturen (`login_negeer`); een login van zo'n adres gaat niet mee. De agent beslist dat zelf op de machine: het adres gaat nog steeds nooit naar de draaier. Een login zonder te bepalen adres (bijvoorbeeld de console) wordt altijd gemeld.
- Mislukte units zonder bestand (`not-found`, zoals een tijdschema dat bij een update is vervallen) tellen niet meer als mislukte dienst.

## 0.2.9

- Logins: de agent leest `/var/log/wtmp` (voor iedereen leesbaar, geen extra rechten) en stuurt nieuwe logins met terminal mee: gebruikersnaam, soort adres (lokaal, lan, tailscale, internet, console of onbekend) en tijd. Het adres zelf gaat nooit mee. Een opdracht zonder terminal (`ssh host opdracht`, scripts, uitrol) staat niet in wtmp en telt dus niet. De eerste keer telt alles wat er al stond als gezien; daarna onthoudt de agent in de werkmap (`logins-tot`) tot waar hij is. De draaier stuurt bij een nieuwe login een melding (uit te zetten per groep of machine).
- Luisterpoorten: `luisterpoorten_lokaal` zegt welke poorten alleen op loopback luisteren, voor de maandelijkse poortcontrole (alleen de poorten die van buiten te bereiken zijn).

## 0.2.8

- OOM-kills op een host met LXC-containers (zoals Proxmox) tellen alleen nog de processen buiten de containers. Elke container meldt zijn eigen OOM-kills al via zijn eigen agent; de host meldde ze tot nu toe nog een keer (uit `/proc/vmstat`), ook voor een container waarvoor de geheugenmeldingen bewust uit staan. De host telt nu `oom_kill` uit `memory.events` van de cgroups op het hoogste niveau op, behalve `lxc` en `lxc.payload.*`. VM's (`qemu.slice`) en de lxc-start-processen (`lxc.monitor`) tellen wel mee. Op een machine zonder LXC-cgroup, op cgroup v1 of als er niets te lezen is: ongewijzigd `/proc/vmstat`. Na de update meldt de host een lagere stand; de draaier neemt die als nieuwe basis, zonder melding.

## 0.2.7

- De pakketlijst (voor de lekkencontrole) wordt na bijwerken opnieuw gelezen zodra `dpkg/status` een minuut stil ligt, niet pas na een dag. Na een `apt upgrade` ziet de tab Lekken de nieuwe versies dan binnen een paar minuten. Verder blijft het een keer per dag. (0.2.6 is overgeslagen: die tag had geen wijzigingenkop en is nooit uitgegeven.)

## 0.2.5

- Per container gaat mee of hij blijvend of tijdelijk is: `auto_remove` (gestart met `--rm`), `herstartbeleid` (no, always, unless-stopped of on-failure) en `compose` (hoort bij een compose-project; een eenmalige `docker compose run` telt niet). De draaier maakt voor een tijdelijke container (zoals een nachtelijke scan of back-up met `docker run --rm`) geen controle meer, zodat die niet meer als verdwenen gemeld wordt. Van de labels leest de agent alleen de twee compose-labels; de rest blijft ongelezen.
- Wachtende updates worden na bijwerken of `apt update` meteen opnieuw geteld, niet pas bij het volgende uur. De agent kijkt elke meting naar de wijzigingstijd van `dpkg/status` en de apt-lijsten (een stat, geen lezen) en telt opnieuw zodra die een minuut stil liggen, zodat een lopende installatie niet steeds een nieuwe telling geeft. Ook "herstart nodig" wordt dan meteen opnieuw bekeken.

## 0.2.4

- Geplande herstart: een bewuste herstart of afsluiting meldt zich vooraf bij de draaier, die dan kort onderhoud zet (standaard 10 minuten, een Proxmox-host 15). Een onverwachte uitval (stroom, crash, hard stoppen, OOM) meldt zich niet en geeft gewoon alarm.
- Nieuwe unit `kalmwacht-agent-afmelden.service`: start bij het opstarten en doet niets; bij het afsluiten stopt systemd hem en draait `kalmwacht-agent -afmelden`, nog voordat het netwerk weg is. Alleen als systemd echt afsluit (reboot.target, kexec.target, poweroff.target of halt.target in de wachtrij), niet bij een stop of herstart van een dienst. Een klein verzoek met het eigen token, soort herstart of uitzetten, hooguit 3 s voor de vraag aan systemd en 3 s voor het verzoek; lukt die vraag niet, dan meldt hij niets (met de reden in het logboek); een onbereikbare draaier houdt het afsluiten niet op.
- Elke meting stuurt `boot_id` mee (een vingerafdruk van deze start van de machine: de boot_id van de kernel en de starttijd van PID 1, zodat ook een herstart van alleen een container telt). De eerste meting na een nieuwe start heeft `terug_na_herstart`; de vorige stand staat in `/var/lib/kalmwacht-agent/bootid`.
- installeer.sh zet de nieuwe unit neer, zet hem aan en start hem (zonder restart, dus zonder afmelding).

## 0.2.3

- In een container (LXC) nooit meer de cijfers van de host. Verbergt de systemd-beveiliging de lxcfs-koppelingen en staat de geheugengrens op de bovenliggende cgroup (memory.max "max", zoals op Proxmox), dan zijn geheugen en swap onbekend in plaats van het geheugen van de hele host. De meting noemt dan in `onleesbaar` welke onderdelen ontbreken, met de melding "eigen cijfers niet leesbaar, zie installatie".
- installeer.sh zet in een container een drop-in (`kalmwacht-agent.service.d/container.conf`) zonder ProtectKernelTunables en ProtectControlGroups, met gerichte alleen-lezen paden. Daarmee blijven de lxcfs-koppelingen zichtbaar en meet de agent de eigen grens. Op een host blijft de dienst even streng.
- Schijf-I/O in een container: een regel "container" uit de eigen io.stat, alleen de apparaten onderaan de stapel (geen dubbel getelde device-mapper-lagen van de host). Niet te lezen: weggelaten.
- Aantal kernen in een container uit cpuset, lxcfs of de cpu-quota, nooit dat van de host.
- In een container tellen de kernel-koppelingen die in een unprivileged LXC altijd falen niet meer als mislukte unit (sys-kernel-config.mount en een paar vergelijkbare).

## 0.2.2

- Geen valse melding "schijf alleen-lezen" meer. De agent leest /proc/self/mountinfo en kijkt alleen naar echte bestandssystemen (ext4, xfs, btrfs, zfs, vfat en dergelijke); proc, sysfs, tmpfs, ramfs, cgroup, lxcfs, overlay en squashfs tellen niet. Alleen-lezen komt uit het bestandssysteem zelf, niet uit een alleen-lezen koppeling (zoals de beveiliging van de eigen systemd-dienst of een LXC).
- Alleen een echte overgang telt: een schijf die sinds de start schrijfbaar was en nu alleen-lezen is, of het root-bestandssysteem dat alleen-lezen is terwijl het normaal schrijfbaar is.

## 0.2.1

- Eerste versie via de releaseketen (GitHub-release, ondertekend, vrijgave per groep). Geen functionele wijzigingen ten opzichte van 0.2.0.

## 0.2.0

- Ondertekende zelfupdate met automatisch terug naar de vorige versie.
- Instellingen per groep vanaf het scherm (ritme, Docker, pakketten, top-processen, verwachte diensten).
- Nieuwe metingen: schijf-I/O, druk en OOM-kills, klok, netwerkfouten, verbindingen per soort, alleen-lezen schijven, eigen verbruik.
- Elk uur: wachtende (beveiligings)updates, herstart nodig, NVMe, snelheid per netwerkkaart; elke 6 uur de Docker-schijf; top-processen bij hoge belasting.
- Dagelijkse pakketlijst (alleen bij een wijziging verstuurd).
