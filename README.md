# cod2-server

Docker runtime for a Call of Duty 2 multiplayer server using Activision's official **1.3 Linux dedicated server** (`cod2_lnxded`). The image is `i386/debian:bookworm-slim` plus `libstdc++5`, an unprivileged user and an entrypoint.

**Neither the server binary nor game data is included.** Mount a read-only folder at `/gamedata` containing:

- `cod2_lnxded`, `main/iw_15.iwd` and `pb/` from the official `cod2-lnxded-1.3-06232006.tar.bz2`
  (sha1 `748a06d63323479c125b8076db41f244898c9b58`)
- `main/iw_00.iwd`…`iw_14.iwd` and `main/localized_english_iw*.iwd` from your game

`/cod2` is the home path (configs, logs). `main/server.cfg` is created only if missing: team deathmatch over the stock maps, PunkBuster off.

```sh
docker run -d --name cod2 -p 28960:28960/udp \
  -v /path/to/cod2:/gamedata:ro -v /path/to/cod2-data:/cod2 \
  --read-only --tmpfs /tmp --cap-drop=ALL --security-opt=no-new-privileges:true \
  -e HOSTNAME="My CoD2 server" ghcr.io/danpowell88/cod2-server:latest
```

| Variable | Default | Purpose |
|---|---|---|
| `PORT` | `28960` | UDP port |
| `HOSTNAME` | `Call of Duty 2` | Server name |
| `GAMETYPE` | `tdm` | dm, tdm, sd, ctf, hq |
| `START_MAP` | `mp_toujane` | First map |
| `MAXCLIENTS` | `20` | Player slots |
| `EXTRA_ARGS` | | Extra `+set`/`+exec` arguments |

## 64-bit inode filesystems

`cod2_lnxded` is a 32-bit binary from 2006 without large-file support. On filesystems with 64-bit inode numbers (XFS, btrfs, Unraid's `/mnt/user`, many FUSE mounts) glibc's legacy `readdir()`/`stat()` fail with `EOVERFLOW`, and the server reports `0 files in iwd files` / `No languages available`. The image preloads a tiny shim (`readdir64shim.c`, built from source) that answers those calls from their 64-bit versions.
