# Docker Day 1 lab pack: Docker Fundamentals and Container Management

Files for the five Day 1 labs. Use them with the Day 1 Lab Guide, on one Ubuntu 24.04 VM per learner
(2 vCPU, 4 GB memory, 20 GB disk, internet access to `download.docker.com` and Docker Hub).

| Path | What it is | Used in |
| --- | --- | --- |
| `config/daemon.json` | Daemon settings: log rotation and live restore | Lab 1.1 |
| `app/` | `tripbook`, a small Python web app (standard library only) | Setup, Labs 1.2 to 1.5 |
| `Dockerfile`, `.dockerignore` | Builds `tripbook:1.0` from `ubuntu:24.04` | Setup, Lab 1.5 |
| `dockerfiles/cmd-entrypoint/` | Shell form, exec form, `ENTRYPOINT` with `CMD` | Lab 1.5 part A |
| `dockerfiles/copy-add/` | `COPY` versus `ADD` with a tar archive | Lab 1.5 part B |
| `dockerfiles/layers/` | One `RUN` per step versus one combined `RUN` | Lab 1.5 part C |
| `dockerfiles/Dockerfile.v1.1` | Solution for `tripbook:1.1` (`STOPSIGNAL`, `HEALTHCHECK`, labels) | Lab 1.5 part D |
| `bin/check.sh` | Read-only checker: `bin/check.sh 1.2` or `bin/check.sh all` | End of every lab |
| `bin/cleanup.sh` | Removes the lab containers, images and archives | After the course |

## The app

`app/server.py` listens on `$PORT` (default 8080) and serves:

- `/` the home page, showing `$GREETING` and the container's host name
- `/api/journeys?to=Lisbon` invented journeys from `app/site/journeys.json`
- `/health` the text `ok`

It logs one line per request to standard output. As PID 1 it ignores `SIGTERM` (Lab 1.2 shows why) and stops cleanly on `SIGINT`.

## Quick start

```bash
cd ~/docker-day1
docker build -t tripbook:1.0 .
docker run -d --name lab-web --init -p 8080:8080 tripbook:1.0
curl http://localhost:8080/health
bin/check.sh 1.2
```

## Notes

- All names, addresses and data are invented: `registry.example.com`, documentation IP ranges, sample journeys.
- Lab-only secrets, never committed. Nothing in these labs needs a password or token; if you log in to a registry,
  type the token at the prompt (`docker login -u <user>`), never on the command line or in a file. `.gitignore`
  excludes `*.env` and `*.tar`.
- `bin/cleanup.sh` leaves Docker Engine, `/etc/docker/daemon.json` and the base images in place.
