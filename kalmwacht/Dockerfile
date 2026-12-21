# Add-on image: Kalmwacht-agent op het Home Assistant-basisimage. De agent (statisch, zie agent/bouw.sh)
# komt als agent-amd64 of agent-aarch64 uit de bouwcontext; BUILD_ARCH zegt welke.
# Standaardwaarde voor als de Supervisor geen BUILD_FROM meegeeft (lokale bouw); build.yaml geeft de echte per arch.
ARG BUILD_FROM=ghcr.io/home-assistant/amd64-base:3.24-2026.11.1
FROM ${BUILD_FROM}

ARG BUILD_ARCH
# --chmod in plaats van RUN chmod: zo is voor aarch64 op een amd64-bouwmachine geen emulatie nodig
COPY --chmod=0755 agent-${BUILD_ARCH} /usr/local/bin/kalmwacht-agent
COPY --chmod=0755 run.sh /run.sh

CMD ["/run.sh"]
