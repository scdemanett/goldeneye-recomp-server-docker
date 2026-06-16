# GoldenEye Recomp Server Docker

Dockerized build of the [GoldenEye Recomp online server](https://github.com/SunJaycy/GoldenEye-Recomp-Server) — a standalone matchmaker + UDP relay for playing the GoldenEye 007 recompilation online.

Images are built automatically via GitHub Actions and published to GitHub Container Registry as multi-arch (`linux/amd64` + `linux/arm64`):

```
ghcr.io/scdemanett/goldeneye-recomp-server-docker:latest
ghcr.io/scdemanett/goldeneye-recomp-server-docker:upstream-225c64e
```

Tags:

- `:latest` — most recent build from `main`
- `:upstream-<short-sha>` — pinned upstream server commit baked into the image (e.g. `upstream-225c64e`)
- `:<short-sha>` — this Docker repo's git commit that produced the image

## Ways to run

| Approach | When to use | Needs this repo? |
| --- | --- | --- |
| **Pull from GHCR** | Portainer, Synology Container Manager, `docker run` | No — just the image |
| **Docker Compose** | Prefer a compose file / Synology Project | Yes — `docker-compose.yml` (+ optional `.env`) |
| **Local build** | Hack on the image or build without CI | Yes — clone + `docker build` |

Most people only need the prebuilt image: `ghcr.io/scdemanett/goldeneye-recomp-server-docker:latest`.

## Configuration

Container env vars (set in Portainer, Container Manager, `docker run`, or compose):

| Variable | Default | Description |
| --- | --- | --- |
| `BIND_IP` | `0.0.0.0` | Address the server binds inside the container. Leave at default unless you know you need a specific interface. |
| `PORT` | `31000` | UDP port the server listens on. Host port mapping must use the same value. |

### `.env` / `.env.example` (Compose only)

These files are **only for Docker Compose**. Compose reads `.env` to fill in `${PORT}` in `docker-compose.yml` so the host port mapping and container env stay aligned.

```bash
cp .env.example .env   # optional — defaults work without this
# edit PORT=31000 if needed
docker compose up -d
```

Not used when you pull from GHCR and create a container in a UI — set the port there instead.

### Local build

Build the image yourself instead of pulling from GHCR:

```bash
docker build -t ge-recomp-server .
```

Optional: pin a specific upstream server commit:

```bash
docker build --build-arg UPSTREAM_REF=225c64eede97e7bfec977d63bcb0cc9454bf30d7 -t ge-recomp-server .
```

Or in `docker-compose.yml`, comment out `image:` and uncomment the `build:` block, then `docker compose up -d --build`.

## Run on Synology (Container Manager)

1. **Registry** → add **GHCR** if needed (`ghcr.io`; log in only if the package is private).
2. **Image** → **Download** → image `scdemanett/goldeneye-recomp-server-docker`, tag `latest` (or **Add from URL**: `ghcr.io/scdemanett/goldeneye-recomp-server-docker:latest`).
3. **Container** → **Create**:
   - Select the downloaded image
   - **Port settings:** local `31000` → container `31000`, type **UDP**
   - **Environment:** `PORT=31000` only if you change the port (match the port mapping)
   - Enable **auto-restart**
4. Finish the wizard and start.

To update: download `:latest` again, then recreate the container from the new image.

Prefer compose? **Project** → paste/upload `docker-compose.yml` from this repo — same image, declarative config.

## Run on Portainer

1. **Images** → **Add image** → `ghcr.io/scdemanett/goldeneye-recomp-server-docker:latest` → **Pull the image**.
2. **Containers** → **Add container**:
   - **Image:** `ghcr.io/scdemanett/goldeneye-recomp-server-docker:latest`
   - **Port mapping:** host `31000` → container `31000`, protocol **UDP**
   - **Env** (optional): `PORT=31000` — only needed if you change the port; then match the port mapping to the same value
   - **Restart policy:** unless stopped
3. Deploy.

To update: pull `:latest` again, then **Recreate** the container.

Prefer compose? Use **Stacks** with the repo's `docker-compose.yml` — same image, just declarative config.

## Run anywhere

```bash
docker run -d --name ge-recomp-server --restart unless-stopped \
  -e PORT=31000 \
  -p 31000:31000/udp \
  ghcr.io/scdemanett/goldeneye-recomp-server-docker:latest
```

If you change `PORT`, update both `-e PORT=…` and `-p host:container/udp` so they match.

## Networking

The server listens on **UDP** (default port **31000**). To let friends reach you:

| Setup | Friends connect to | Notes |
| --- | --- | --- |
| Same PC / LAN | your LAN IP | nothing else needed |
| [playit.gg](https://playit.gg) | the address playit gives you | free UDP tunnel, no port-forward; use the **playit port** in `PORT` / compose |
| Public IP / NAS / VPS | your public IP + port | forward inbound **UDP** on that port to the host running the container |
| Hamachi | your Hamachi IP | easy, no port-forward |

Friends enter `your-address:port` in the game's **ONLINE** menu.

Only the machine running this server needs the port reachable — players connect outbound, so they don't need port forwarding.

## Updating to a newer upstream version

The image is pinned to a specific upstream commit via the `UPSTREAM_REF` build arg in the [`Dockerfile`](./Dockerfile). To pick up upstream changes:

1. Edit `UPSTREAM_REF` in the `Dockerfile` (and the `UPSTREAM_REF` default in [`.github/workflows/build.yml`](./.github/workflows/build.yml)) to the new commit SHA, tag, or branch.
2. Commit and push to `main` — GitHub Actions rebuilds and republishes `:latest` and a new `:upstream-<short-sha>` tag.
3. On your host, pull the new image and recreate the container.

You can also trigger a manual rebuild from the **Actions** tab with a custom `upstream_ref` input without editing the Dockerfile.

## Credits

Server code by [SunJaycy](https://github.com/SunJaycy/GoldenEye-Recomp-Server) (released into the public domain). This repo only adds the Docker packaging.
