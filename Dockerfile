# Call of Duty 2 multiplayer dedicated server runtime for the official 1.3 Linux server (cod2_lnxded).
# Neither the server binary nor any game data is included: mount them (see README).
FROM i386/debian:bookworm-slim AS shim
RUN apt-get update && apt-get install -y --no-install-recommends gcc libc6-dev && rm -rf /var/lib/apt/lists/*
COPY readdir64shim.c /src/
RUN gcc -O2 -shared -fPIC -o /src/readdir64shim.so /src/readdir64shim.c

FROM i386/debian:bookworm-slim
LABEL org.opencontainers.image.title="Call of Duty 2 server runtime (cod2_lnxded 1.3)" \
      org.opencontainers.image.source="https://github.com/danpowell88/cod2-server"
RUN apt-get update && apt-get install -y --no-install-recommends libstdc++5 && rm -rf /var/lib/apt/lists/* && \
    useradd -r -u 10001 -m -d /cod2 -s /usr/sbin/nologin cod2
COPY --from=shim /src/readdir64shim.so /opt/readdir64shim.so
COPY entrypoint.sh server.cfg /opt/
RUN chmod 755 /opt/entrypoint.sh
ENV PORT=28960 \
    HOSTNAME="Call of Duty 2" \
    GAMETYPE=tdm \
    START_MAP=mp_toujane \
    MAXCLIENTS=20 \
    EXTRA_ARGS="" \
    HOME=/cod2 \
    LD_PRELOAD=/opt/readdir64shim.so
# /cod2: home path (configs, logs) - persisted. /gamedata: read-only folder with cod2_lnxded and main/ (iw_00..iw_15.iwd + localized_*.iwd).
VOLUME ["/cod2"]
USER cod2
EXPOSE 28960/udp
ENTRYPOINT ["/opt/entrypoint.sh"]
