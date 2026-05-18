# USER_DOC — User & Administrator Documentation

> This document explains how to use and manage the Inception project stack.  
> No Docker expertise required — just follow the steps below.

---

## Table of Contents

1. [What This Project Provides](#1-what-this-project-provides)
2. [Start and Stop the Project](#2-start-and-stop-the-project)
3. [Access the Website and Admin Panel](#3-access-the-website-and-admin-panel)
4. [Credentials and Secrets](#4-credentials-and-secrets)
5. [Check That Services Are Running](#5-check-that-services-are-running)

---

## 1. What This Project Provides

The Inception stack runs three services inside Docker containers:

| Service      | Role                                                                 |
|--------------|----------------------------------------------------------------------|
| **NGINX**    | Web server. Handles all incoming HTTPS traffic (port 443).           |
| **WordPress**| Content Management System (CMS). The website you visit and manage.   |
| **MariaDB**  | Database. Stores all WordPress content, users, and settings.         |

> **Note:** HTTP (port 80) is not used. All traffic goes through HTTPS only.  
> Your browser may show a security warning because the certificate is self-signed — this is expected. Click "Advanced" → "Accept the Risk and Continue" to proceed.

---

## 2. Start and Stop the Project

Open a terminal at the root of the repository and run:

### Start everything

```bash
make
```

This builds the Docker images (first time only) and starts all containers.

### Stop the containers (keep your data)

```bash
make down
```

Stops all running containers. Your database and files are preserved.

### Full reset (delete all data)

```bash
make fclean
```

> ⚠️ **Warning:** This stops containers **and deletes all volumes** (database, WordPress files).  
> All content will be lost. Use only when you want to start from scratch.

### Rebuild from scratch

```bash
make re
```

Equivalent to `make fclean` followed by `make`. Rebuilds all images and restarts.

---

## 3. Access the Website and Admin Panel

Once the project is running, open your browser and go to:

| What                  | URL                                      |
|-----------------------|------------------------------------------|
| 🌐 WordPress website  | `https://login.42.fr`                    |
| 🔧 WordPress admin    | `https://login.42.fr/wp-admin`           |

> Replace `login` with your actual 42 login (e.g., `https://jdoe.42.fr`).

### First-time browser warning

Because the SSL certificate is self-signed, your browser will display a warning.  
This is **normal** — just click through to accept and continue.

---

## 4. Credentials and Secrets

This project splits configuration into two parts: **non-sensitive variables** in a `.env` file, and **passwords** in dedicated secret files. Neither is committed to Git.

---

### Part 1 — Environment variables (`srcs/.env`)

This file holds general configuration: names, usernames, domain, titles — everything except passwords.

```
srcs/.env
```

| Variable         | Value / Description                        |
|------------------|--------------------------------------------|
| `MYSQL_DATABASE` | — name of the database                     |
| `MYSQL_USER`     | — MariaDB user for WordPress               |
| `DOMAIN_NAME`    | — your site's domain                       |
| `WP_TITLE`       | — WordPress site title                     |
| `WP_ADMIN_USER`  | — WordPress admin username                 |
| `WP_ADMIN_EMAIL` | — WordPress admin email                    |
| `WP_USER`        | — WordPress regular user                   |
| `WP_USER_EMAIL`  | — regular user email                       |

> ⚠️ This file must **not** be shared or committed to Git (it is listed in `.gitignore`).

---

### Part 2 — Secret files (`secrets/`)

Passwords are stored as plain text files inside a `secrets/` directory. Docker reads these files directly and injects them securely into the containers — they are never exposed as environment variables.

```
secrets/
├── db_password.txt          ← MariaDB password for the WordPress user
├── wp_admin_password.txt    ← WordPress administrator password
└── wp_user_password.txt     ← WordPress regular user password
```

Each file contains **only the password**, with no extra spaces or blank lines. Example:

```
mysecurepassword123
```

> ⚠️ The `secrets/` directory must **not** be committed to Git. Make sure it is listed in `.gitignore`.

---

### How to update credentials

**To change a non-sensitive value** (username, email, domain…):
1. Edit `srcs/.env` with a text editor.
2. Run `make fclean` then `make` to rebuild with the new values.

**To change a password:**
1. Open the relevant file in `secrets/` (e.g. `secrets/db_password.txt`).
2. Replace the content with the new password.
3. Run `make fclean` then `make` to apply the change.

> ⚠️ `make fclean` deletes all volumes and data. Make sure you have a backup if needed.

---

## 5. Check That Services Are Running

### List all running containers

```bash
docker ps
```

You should see three containers listed and their status as **Up**:

```
CONTAINER ID   IMAGE         STATUS        NAMES
xxxxxxxxxxxx   nginx         Up X minutes  nginx
xxxxxxxxxxxx   wordpress     Up X minutes  wordpress
xxxxxxxxxxxx   mariadb       Up X minutes  mariadb
```

If a container is missing or shows `Exited`, check the logs (see below).

### Read a container's logs

```bash
docker logs nginx
docker logs wordpress
docker logs mariadb
```

Look for any error messages. If the service started correctly, you'll see a normal startup output with no critical errors.

### Test the website is reachable

```bash
curl -k https://login.42.fr
```

> Replace `login` with your actual 42 login.  
> The `-k` flag ignores the self-signed certificate warning.  
> You should receive an HTML response (the WordPress page).

### Quick health summary

| What to check               | Command                          | Expected result             |
|-----------------------------|----------------------------------|-----------------------------|
| All containers are up       | `docker ps`                      | 3 containers, status: Up    |
| NGINX is serving HTTPS      | `curl -k https://login.42.fr`    | HTML output                 |
| WordPress admin accessible  | Open browser → `/wp-admin`       | Login page appears          |
| No container errors         | `docker logs <name>`             | No fatal errors in output   |

---

*For developer setup and technical details, refer to [DEV_DOC.md](./DEV_DOC.md).*