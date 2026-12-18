#!/bin/sh
# Run the official cod2_lnxded from the read-only /gamedata, with configs and logs in /cod2.
set -eu
[ -x /gamedata/cod2_lnxded ] || { echo "Mount a folder containing cod2_lnxded (1.3) and main/ at /gamedata." >&2; exit 1; }
[ -e /gamedata/main/iw_15.iwd ] || { echo "/gamedata/main/iw_15.iwd missing: the 1.3 server needs it (it ships in the 1.3 Linux server archive)." >&2; exit 1; }
mkdir -p /cod2/main
[ -e /cod2/main/server.cfg ] || cp /opt/server.cfg /cod2/main/server.cfg
cd /gamedata
exec ./cod2_lnxded +set fs_basepath /gamedata +set fs_homepath /cod2 +set dedicated 2 +set net_port "$PORT" \
  +set sv_maxclients "$MAXCLIENTS" +set g_gametype "$GAMETYPE" +exec server.cfg +set sv_hostname "$HOSTNAME" \
  ${EXTRA_ARGS} +map "$START_MAP"
