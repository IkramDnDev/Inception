# DEV_DOC — Developer Documentation

> This document is intended for developers who want to set up, build, modify, or debug the Inception project from scratch.

---

## Table of Contents

1. [Prerequisites](#1-prerequisites)
2. [Project Structure](#2-project-structure)
3. [Environment Setup](#3-environment-setup)
4. [Build and Launch](#4-build-and-launch)
5. [Container Management Commands](#5-container-management-commands)
6. [Data Persistence](#6-data-persistence)

---

## 1. Prerequisites

Make sure the following tools are installed on your machine before starting:

| Tool               | Minimum version | Check command          |
|--------------------|-----------------|------------------------|
| Docker             | 20.x            | `docker --version`     |
| Docker Compose     | 2.x (plugin)    | `docker compose version` |
| make               | any             | `make --version`       |
| openssl            | any             | `openssl version`      |

### System requirements

- Ports **443** must be free (HTTPS). Port 80 is not used.
- The domain `login.42.fr` must resolve to `127.0.0.1` on your machine.

Add the following line to your `/etc/hosts` file if it is not already there:

```bash
127.0.0.1    <your_login>.42.fr
```

> On the 42 school machines this is usually handled by the Makefile. Check yours to confirm.

---

## 2. Project Structure

```
inception/
│
├── .gitignore
├── Makefile                          ← All build and management commands
├── README.md                         ← Project overview
├── USER_DOC.md                       ← User documentation
├── DEV_DOC.md                        ← Developer documentation (this file)
│
├── secrets/                          ← Password files (NOT committed to Git)
│   ├── db_password.txt               ← MariaDB user password
│   ├── wp_admin_password.txt         ← WordPress admin password
│   └── wp_user_password.txt          ← WordPress regular user password
│
└── srcs/
    ├── .env                          ← Non-sensitive config (NOT committed to Git)
    ├── docker-compose.yml            ← Defines all services, networks, volumes
    │
    └── requirements/
        ├── nginx/
        │   ├── Dockerfile
        │   └── conf/
        │       └── nginx.conf        ← NGINX virtual host (TLSv1.2/1.3, port 443)
        │
        ├── wordpress/
        │   ├── Dockerfile
        │   ├── conf/
        │   │   └── www.conf          ← PHP-FPM pool config (socket, workers)
        │   └── tools/
        │       └── setup.sh          ← WP-CLI setup script (runs at container start)
        │
        └── mariadb/
            ├── Dockerfile
            ├── conf/
            │   └── 50-server.cnf     ← MariaDB server config (bind address, charset)
            └── tools/
                └── setup.sh          ← DB init script (creates user, database)
```

### Key files at a glance

| File | Purpose |
|------|---------|
| `docker-compose.yml` | Wires all services together: build context, volumes, secrets, networks, and dependencies (`depends_on`). |
| `nginx/conf/nginx.conf` | Configures the HTTPS virtual host on port 443 with TLSv1.2/1.3 only. Proxies PHP requests to WordPress via FastCGI on port 9000. |
| `wordpress/conf/www.conf` | PHP-FPM pool settings: listens on port 9000, controls worker processes. Replaces the default pool config inside the container. |
| `wordpress/tools/setup.sh` | Runs once at container startup via `CMD`. Uses WP-CLI to install WordPress, create the admin user and regular user, and configure the site — reading credentials from `/run/secrets/`. |
| `mariadb/conf/50-server.cnf` | Adjusts MariaDB server defaults: bind address, character set, collation. Dropped into `/etc/mysql/mariadb.conf.d/` inside the image. |
| `mariadb/tools/setup.sh` | Runs once at container startup. Initializes the database, creates the WordPress user with the correct privileges, and sets the root password — reading values from `/run/secrets/`. |

---

## 3. Environment Setup

The project requires two configuration sources to be created manually before the first build: the `.env` file and the `secrets/` directory. Neither is provided in the repository.

### Step 1 — Create the `.env` file

Create the file at `srcs/.env` with the following content:

```properties
# MariaDB configuration
MYSQL_DATABASE=wordpress
MYSQL_USER=username_db

# WordPress configuration
DOMAIN_NAME=login.42.fr
WP_TITLE=Inception_Project
WP_ADMIN_USER=username_of_admin
WP_ADMIN_EMAIL=password_of_admin

# WordPress regular user
WP_USER=another_user
WP_USER_EMAIL=password_user
```

> This file contains only **non-sensitive** values. Passwords are never stored here.

### Step 2 — Create the secret files

Create the `secrets/` directory at the root of the repository and populate each file with a password of your choice:

```bash
mkdir -p secrets

echo "your_db_password"       > secrets/db_password.txt
echo "your_admin_password"    > secrets/wp_admin_password.txt
echo "your_user_password"     > secrets/wp_user_password.txt
```

> Each file must contain **only the password** — no trailing newline, no spaces.  
> These files are mounted by Docker Compose as [Docker secrets](https://docs.docker.com/compose/use-secrets/) and injected securely into the containers at runtime.

### How secrets are used in `docker-compose.yml`

Secrets are declared at the top level and referenced per service:

```yaml
secrets:
  db_password:
    file: ../secrets/db_password.txt
  wp_admin_password:
    file: ../secrets/wp_admin_password.txt
  wp_user_password:
    file: ../secrets/wp_user_password.txt

services:
  mariadb:
    secrets:
      - db_password
    # Inside the container, the secret is readable at:
    # /run/secrets/db_password

  wordpress:
    secrets:
      - db_password
      - wp_admin_password
      - wp_user_password
```

Inside each container, secrets are available as files under `/run/secrets/`. Scripts read them with:

```bash
DB_PASSWORD=$(cat /run/secrets/db_password)
```

### Step 3 — Verify `.gitignore`

Make sure both `srcs/.env` and `secrets/` are excluded from version control:

```
# .gitignore
srcs/.env
secrets/
```

---

## 4. Build and Launch

All operations are handled through the `Makefile`. Run every command from the **root of the repository**.

### Build images and start all containers

```bash
make
```

This runs `docker compose build` followed by `docker compose up -d`. On the first run, Docker will:
1. Build custom images for NGINX, WordPress, and MariaDB from their Dockerfiles.
2. Create the Docker volumes for persistent data.
3. Start all three containers in detached mode.

Subsequent runs skip the build if images already exist.

### Stop containers (preserve data)

```bash
make down
```

Runs `docker compose down`. Containers are stopped and removed, but volumes and images are kept. All database and WordPress data is preserved.

### Full teardown (delete everything)

```bash
make fclean
```

Stops containers and removes all Docker volumes. All data (database, WordPress uploads) is permanently deleted. Images are also removed.

> ⚠️ Use this when you want a completely fresh environment.

### Rebuild from scratch

```bash
make re
```

Shortcut for `make fclean && make`. Rebuilts all images and restarts with a clean state.

### Reference — all Makefile targets

| Target       | Effect                                              |
|--------------|-----------------------------------------------------|
| `make`       | Build images + start all containers                 |
| `make down`  | Stop and remove containers (volumes kept)           |
| `make fclean` | Stop containers + delete volumes + remove images    |
| `make re`    | Full clean rebuild (`fclean` + `make`)               |

### Container startup order

Docker Compose starts services in dependency order defined by `depends_on` in `docker-compose.yml`:

```
mariadb  →  wordpress  →  nginx
```

MariaDB must be ready before WordPress tries to connect to it. NGINX starts last since it proxies to WordPress. If you see WordPress crashing on first boot, it is usually because MariaDB has not finished initializing yet — `make re` fixes this.

### Dockerfile overview

Each service has its own `Dockerfile` under `srcs/requirements/<service>/`. All images are built on **Alpine Linux** (or Debian, depending on your base) and contain only what is strictly necessary — no package managers left behind, no unnecessary services.

| Image      | Base          | Key packages installed                        |
|------------|---------------|-----------------------------------------------|
| `nginx`    | Alpine        | `nginx`, `openssl` (for self-signed cert)     |
| `wordpress`| Alpine        | `php83`, `php83-fpm`, `php83-mysqli`, `wp-cli`|
| `mariadb`  | Alpine        | `mariadb`, `mariadb-client`                   |

The SSL certificate for NGINX is generated at build time using `openssl` and baked into the image. It is self-signed and valid for the `login.42.fr` domain.

---

## 5. Container Management Commands

### View running containers

```bash
docker ps
```

All three containers should appear with status `Up`:

```
CONTAINER ID   IMAGE              STATUS          NAMES
xxxxxxxxxxxx   inception-nginx    Up X minutes    nginx
xxxxxxxxxxxx   inception-wp       Up X minutes    wordpress
xxxxxxxxxxxx   inception-mariadb  Up X minutes    mariadb
```

### Enter a container shell

```bash
docker exec -it nginx      sh
docker exec -it wordpress  sh
docker exec -it mariadb    sh
```

> Most custom images use Alpine Linux, so use `sh` instead of `bash`.

### View container logs

```bash
docker logs nginx
docker logs wordpress
docker logs mariadb

# Follow logs in real time
docker logs -f wordpress
```

### Inspect a container (network, mounts, env)

```bash
docker inspect wordpress
```

Useful for checking which volumes are mounted, what network the container is on, and what environment variables are injected.

### View Docker networks

```bash
docker network ls
docker network inspect inception_network
```

All three containers communicate on a custom bridge network defined in `docker-compose.yml`. No container is exposed to the host directly except NGINX on port 443.

### View Docker volumes

```bash
docker volume ls
```

Expected volumes:

| Volume name           | Mounted in    | Path inside container     |
|-----------------------|---------------|---------------------------|
| `inception_db_data`   | mariadb       | `/var/lib/mysql`          |
| `inception_wp_data`   | wordpress     | `/var/www/html`           |

---

## 6. Data Persistence

### How it works

Docker volumes store data outside the container filesystem. This means:

- Stopping or removing containers (`make down`) does **not** delete the data.
- Only `make fclean` (which removes volumes) wipes everything.

### Where data lives

| Data                        | Volume               | Host path (approximate)                        |
|-----------------------------|----------------------|------------------------------------------------|
| MariaDB database files      | `inception_db_data`  | `/home/idahhan/data/mariadb/` *(or per Makefile)* |
| WordPress core + uploads    | `inception_wp_data`  | `/home/idahhan/data/wordpress/` *(or per Makefile)* |

> The exact host paths depend on how volumes are declared in `docker-compose.yml`.  
> If you use named volumes (not bind mounts), Docker manages the path internally under `/var/lib/docker/volumes/`.

### Check what is stored in a volume

```bash
# Inspect volume metadata
docker volume inspect inception_db_data

# Browse volume content directly (via container)
docker exec -it mariadb ls /var/lib/mysql
docker exec -it wordpress ls /var/www/html
```

### Connect to the MariaDB database directly

```bash
docker exec -it mariadb mariadb -u idahhan -p wordpress
# Enter the password from secrets/db_password.txt when prompted
```

Or as root:

```bash
docker exec -it mariadb mariadb -u root -p
# Enter the root password when prompted
```

### Backup the database manually

```bash
docker exec mariadb mariadb-dump -u root -p wordpress > backup.sql
```

---

*For end-user instructions (start/stop, access, credentials), refer to [USER_DOC.md](./USER_DOC.md).*