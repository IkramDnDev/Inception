<p align="center"><i>This project has been created as part of the 42 curriculum by idahhan.</i></p>

<p align="center">
<pre>
                            ____                      __  _             
                           /  _/___  ________  ____  / /_(_)___  ____  
                           / // __ \/ ___/ _ \/ __ \/ __/ / __ \/ __ \ 
                         _/ // / / / /__/  __/ /_/ / /_/ / /_/ / / / / 
                        /___/_/ /_/\___/\___/ .___/\__/_/\____/_/ /_/  
                                           /_/                         
</pre>
</p>

<p align="center"><b>A secure and minimal web infrastructure, orchestrated with Docker Compose.</b></p>

<p align="center">
<img src="https://img.shields.io/badge/Docker-2496ED?style=for-the-badge&logo=docker&logoColor=white" />
<img src="https://img.shields.io/badge/NGINX-009639?style=for-the-badge&logo=nginx&logoColor=white" />
<img src="https://img.shields.io/badge/WordPress-21759B?style=for-the-badge&logo=wordpress&logoColor=white" />
<img src="https://img.shields.io/badge/MariaDB-003545?style=for-the-badge&logo=mariadb&logoColor=white" />
<img src="https://img.shields.io/badge/Debian_Linux-0D597F?style=for-the-badge&logo=debian-linux&logoColor=white" />
</p>

## Table of Contents

- [Description](#description)
  - [Architecture Overview](#architecture-overview)
- [Instructions](#instructions)
  - [Project Structure](#project-structure)
  - [Installation](#installation)
- [Project Description](#project-description)
  - [Virtual Machines vs Docker](#virtual-machines-vs-docker)
  - [Secrets vs Environment Variables](#secrets-vs-environment-variables)
  - [Docker Network vs Host Network](#docker-network-vs-host-network)
  - [Docker Volumes vs Bind Mounts](#docker-volumes-vs-bind-mounts)
- [Resources](#resources)
  - [Docker and Containers](#docker-and-containers)
  - [Services](#services)
  - [Security and TLS](#security-and-tls)
- [AI Usage Disclosure](#ai-usage-disclosure)

## Description

The **Inception** project is a system administration and containerization project that focuses on building a secure, multi-service web infrastructure from scratch using Docker and Docker Compose. Unlike traditional deployments or pre-built images, this project emphasizes full control over the environment by requiring each service to be manually configured on a minimal Debian base system.

The infrastructure is composed of three core services working together:

- NGINX, acting as a reverse proxy and the only public entry point, serving content exclusively over HTTPS via TLS encryption 
- WordPress, providing the dynamic application layer powered by PHP-FPM  
- MariaDB, ensuring persistent data storage within an isolated container  

The main objective of this project is to understand how to design, deploy, and manage a reproducible and isolated infrastructure using containers. It addresses common challenges found in traditional system setups—such as environment inconsistency, manual configuration, and lack of portability—by leveraging containerization to ensure reliability, scalability, and security.

Through this implementation, key concepts such as container networking, data persistence using volumes, service orchestration, and secure configuration practices are explored in a practical and controlled environment.

### Architecture Overview

The architecture is isolated within a single Docker bridge network named inception. NGINX serves as the sole external entry point, exposing only port 443 for secure HTTPS traffic. From there, NGINX routes PHP requests to WordPress via FastCGI on port 9000, while WordPress communicates internally with MariaDB on port 3306 for database operations.

**System Architecture Diagram**
```
                    [ WWW / Browser ]
                            │
                            │ HTTPS (TLS) Port 443
                            ▼
                    ┌────────────────────────────────────────────────────────────┐
                    │                       HOST MACHINE                         │
                    │                                                            │
                    │  ┌─────────────────────────────────────────────────────┐   │
                    │  │                DOCKER BRIDGE NETWORK                │   │
                    │  │                                                     │   │
                    │  │   ┌──────────────┐        SQL (3306)    ┌─────────┐ │   │
                    │  │   │  MariaDB     │◄─────────────────────│WordPress│ │   │
                    │  │   │  Container   │                      │Container│ │   │
                    │  │   └──────┬───────┘                      └───┬─────┘ │   │ 
                    │  │          │                                  │       │   │
                    │  │          │                                  │ 9000  │   │
                    │  │          │                                  ▼       │   │
                    │  │          │                           ┌────────────┐ │   │
                    │  │          │                           │   NGINX    │ │   │
                    │  │          │                           │ Container  │ │   │
                    │  │          │                           └────┬───────┘ │   │
                    │  └──────────┼────────────────────────────────┼─────────┘   │
                    │             │                                │             │
                    │             ▼                                ▼             │
                    │      ┌────────────┐                    ┌────────────┐      │
                    │      │ DB Volume  │                    │ WP Volume  │      │
                    │      │ Persistence│                    │ Persistence│      │
                    │      └────────────┘                    └────────────┘      │
                    └────────────────────────────────────────────────────────────┘
```
**Communication flow:**

1. A user sends an HTTPS request to the domain `https://<login>.42.fr`
2. NGINX receives the request on port `443` and handles TLS encryption/decryption
3. If the request targets a dynamic PHP resource, NGINX forwards it to WordPress via FastCGI (port `9000`)
4. WordPress processes the request using PHP-FPM and determines if database access is required
5. If needed, WordPress queries MariaDB on port `3306` to retrieve or store data
6. MariaDB responds with the requested information
7. WordPress generates the final HTML response
8. NGINX sends the response back to the client

## Instructions

### Prerequisites

Make sure the following are available on your system (or your Virtual Machine) before starting:

- A **Virtual Machine** running a Linux distribution — **Alpine** or **Debian** strongly recommended
- **Docker Engine** installed — [Install Docker](https://docs.docker.com/engine/install/)
- **Docker Compose** v2 or higher installed — [Install Compose](https://docs.docker.com/compose/install/)
- `make` utility (`sudo apt install make` on Debian / `sudo apk add make` on Alpine)
- `sudo` or root access on the machine
- Minimum **4 GB RAM** and **20 GB free disk space**
- `openssl` installed (for generating the self-signed TLS certificate)

**Project Structure**
```
inception/
│
├── .gitignore
├── Makefile                          ← All build and management commands
├── README.md                         ← documentation of all project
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
        │       └── nginx.conf        ← NGINX config (TLSv1.2/1.3, port 443)
        │
        ├── wordpress/
        │   ├── Dockerfile
        │   └── conf/
        │       └── www.conf          ← Wordpress config
        │   └── tools/
        │       └── setup.sh          ← WP-CLI setup script
        │
        └── mariadb/
            ├── Dockerfile
            └── conf/
                └── 50-server.cnf     ← DB init script
            └── tools/
                └── setup.sh          ← Mariadb config
```
### Installation

**Step 1 — Clone the repository**

```bash
git clone https://github.com/<your_login>/inception.git
cd inception
```
---

**Step 2 — Add your domain to `/etc/hosts`**

To access the website using your custom domain, map it to your local machine by editing the `/etc/hosts` file:

```bash
sudo nano /etc/hosts
```
Add the following line:
```bash
127.0.0.1    <your_login>.42.fr
```
---

**Step 3 — Create your secrets**

Create the required secret files inside the `secrets/` directory. Each file must contain only the corresponding password:

```bash
mkdir -p secrets
echo "your_db_password" > secrets/db_password.txt
echo "your_db_root_password" > secrets/db_root_password.txt
echo "your_wp_admin_password" > secrets/wp_admin_password.txt
echo "your_wp_user_password" > secrets/wp_user_password.txt
```
> Make sure `secrets/` is listed in `.gitignore`. These files must **never** be committed or pushed to any remote repository.

---

**Step 4 — Configure the `.env` file**

Edit the `.env` file inside the `srcs/` directory and set the required environment variables:

```bash
nano srcs/.env
```

```env
# === Domain ===
DOMAIN_NAME=<your_login>.42.fr        # The full domain name for your WordPress site

# === MariaDB ===
MYSQL_DATABASE=wordpress              # Name of the database WordPress will use
MYSQL_USER=<your_login>               # MariaDB user that WordPress connects as

# === WordPress ===
WP_ADMIN_USER=<your_login>            # Username for the WordPress admin account
WP_ADMIN_EMAIL=you@student.42.fr      # Admin email address
WP_USER=wpuser                        # A second, non-admin WordPress user
WP_USER_EMAIL=wpuser@student.42.fr    # Second user email address
WP_TITLE=Inception_Project            # Title of the Site

```
> Passwords are **not** in this file — they are loaded at runtime from the `secrets/` directory via Docker secrets.

---

**Step 5 — Check the Makefile data path**

Make sure the data directory paths defined in the Makefile match your system:

```makefile
/home/<your_login>/data/mariadb
/home/<your_login>/data/wordpress
```
Update <your_login> if needed to avoid permission issues. These directories are used to store persistent data for MariaDB and WordPress.

---

**Step 6 — Build and start the infrastructure**

Run the following command to build and start all services:

```bash
make
```
This command will:
- Create the required data directories
- Build all Docker images
- Start the containers in detached mode

**Available Makefile Commands**

| Command       | Description                                                       |
|---------------|-------------------------------------------------------------------|
| `make`        | Builds and starts the full infrastructure                         |
| `make up`     | Starts the infrastructure (build + run)                           |
| `make down`   | Stops and removes all running containers                          |
| `make fclean` | Stops containers, removes images, and deletes all persistent data |
| `make re`     | Fully resets the project (clean + rebuild)                        |

> `make fclean` **permanently deletes** all WordPress files and the entire MariaDB database. Use with extreme care.

---

**Step 7 — Access the WordPress site**

Once the infrastructure is running, open your browser and go to:

```bash
https://<your_login>.42.fr
```
Make sure your /etc/hosts file is correctly configured so the domain points to 127.0.0.1.

---

## project-description

### What is Docker and Why Use It Here?

Docker is a containerization platform that packages applications and their dependencies into isolated, immutable environments. In this project, it decouples our web infrastructure from the host OS, ensuring Nginx, WordPress, and MariaDB run identically across any machine. By forcing us to build each service from a minimal Debian Bullseye base layer rather than pre-built stacks, Docker grants granular control over system daemons, user privileges, and structural ports, minimizing the security attack surface while ensuring environment consistency.

### Virtual Machines vs Docker

To understand the core architectural choices of this project, it is essential to analyze how virtualization differs from containerization. 

#### **Virtual Machines (VMs)**
- Rely on hardware-level virtualization managed entirely by a Hypervisor layer.
- Emulate a complete physical computer system, packing a heavy standalone Guest OS, dedicated kernel, and virtual device drivers.
- Introduce immense resource overhead, consuming gigabytes of RAM and storage disk space for each running instance.
- Suffer from slow boot times due to the guest kernel needing to fully initialize independent virtual hardware tables.

#### **Docker**
- Utilize OS-level containerization by directly sharing and communicating with the host machine's Linux kernel.
- Achieve strict, secure process isolation through native kernel features like **Namespaces** (isolating networks, processes, mounts, and users).
- Control and meter hardware resource allocation like CPU and RAM footprints via **Control Groups (cgroups)**.
- Pack only the explicit application binaries and configuration files required, making them lightweight, highly efficient, and capable of booting in milliseconds.

| Feature                 | Virtual Machines (VMs)                                | Docker Containers                                           |
| :---                    | :---                                                  | :---                                                        |
| **Architecture**        | Hardware-level virtualization via Hypervisor          | OS-level virtualization sharing the Host Kernel             |
| **Guest OS**            | Requires a full, standalone Guest OS per VM           | No Guest OS; packs only necessary binaries/libs             |
| **Resource Efficiency** | High overhead (heavy RAM, CPU, and disk usage)        | Minimal overhead (lightweight, minimal RAM/disk footprints) |
| **Boot Time**           | Minutes (requires complete OS boot sequence)          | Milliseconds (starts instantly as a standard host process)  |
| **Isolation Mechanics** | Total hardware and kernel encapsulation               | Process-level isolation via Kernel Namespaces & Cgroups     |
| **Portability**         | Heavy and difficult to port across cloud environments | Highly portable; runs identically on any system with Docker |
| **Size**                | Typically Gigabytes (GB)                              | Typically Megabytes (MB)                                    |

---

### Secrets vs Environment Variables

Managing sensitive configuration data requires a strict architectural separation between non-privileged variables and protected credentials.

#### **Environment Variables (`.env`)**
- Formatted as plaintext key-value pairs injected directly into the container's runtime environment block.
- Perfect for non-sensitive operational parameters such as domain names (`WP_URL=idahhan.42.fr`), application paths, or database names.
- Fundamentally insecure for cryptographic keys or database credentials because they reside permanently in the system memory.
- Inherited by all child processes and remains completely visible to anyone with terminal access through basic diagnostic commands like `docker inspect` or the container-internal `env` command.

#### **Docker Secrets**
- Engineered explicitly to secure highly sensitive production data like root passwords, database credentials, and SSL certificates.
- Read by the container runtime engine and mounted exclusively as temporary, in-memory files at `/run/secrets/<secret_name>` using a virtual volatile file system (**RAMfs**).
- Because they exist solely in volatile RAM, they never touch the non-volatile storage layers of the disk, leaving zero trace in the image build layers.
- Automatically unmounted and completely wiped from the system memory the exact millisecond the container daemon drops or stops.

| Feature                  | Environment Variables             | Docker Secrets                             |
|--------------------------|-----------------------------------|--------------------------------------------|
| **Storage location**     | `.env` file or compose config     | Host file → mounted at `/run/secrets/`     |
| **Visible in `inspect`** | Yes                               | No                                         |
| **Risk of log exposure** | Yes — can appear in error logs    | No — never part of env or process output   |
| **Access control**       | All processes in the container    | Only containers declared under `secrets:`  |
| **Best for**             | Domain names, ports, DB names     | Passwords, API tokens, private keys        |

---

### Docker Network vs Host Network

Network configuration directly impacts container isolation, service discovery, and security posture within a virtualized system.

#### **Docker Network (Bridge Mode)**
- Creates a private, dedicated virtual software bridge inside the host system, giving each container its own unique internal IP address (e.g., `172.18.0.0/16`).
- Implements Docker's embedded DNS engine, allowing containers to resolve and communicate with each other dynamically using their service names as hostnames.
- Keeps all ports completely closed to the outside world by default. Ports are only exposed if explicitly mapped in the Compose file, establishing a perimeter of **least privilege**.
- Allows the WordPress container to securely query the MariaDB container internally over port `3306` while blocking external internet actors from scanning or attacking the database.

#### **Host Network (`network: host`)**
- Removes network boundaries between the container and the host entirely, forcing the container to share the host's network stack directly.
- Binds internal container daemons directly to the host machine's physical network interfaces. If Nginx listens on port `443`, it immediately occupies port `443` of the host without any port-forwarding layer.
- Increases the risk of port collisions, as two containers cannot bind to the same host port simultaneously, breaking service redundancy.
- Eliminates routing latency and maximizes throughput by bypassing the virtual software bridge, but strips away security isolation and container metadata protection.

| Feature | Docker Network (Bridge Mode) | Host Network (`network: host`) |
| :--- | :--- | :--- |
| **Isolation Layer** | Dedicated, isolated virtual software network | No isolation; shares the host’s network space |
| **IP Addressing** | Each container gets a unique, private internal IP | Shared directly with the Host machine's IP |
| **Service Discovery** | Native DNS; containers resolve via service names | Must rely on host IPs and manual port handling |
| **Port Mapping** | Required to expose services to the host (`443:443`) | Automatic; services bind directly to host ports |
| **Security Risk** | Minimal; internal services are hidden from public | Elevated; internal service daemons are directly exposed |
| **Performance** | Minor routing overhead via virtual network bridge | Bare-metal performance with zero routing overhead |

---

## Resources

### Docker and Containers

- [Docker Official Documentation](https://docs.docker.com/) — The complete reference for all Docker features
- [Docker Compose File Reference](https://docs.docker.com/compose/compose-file/) — Full syntax for `docker-compose.yml`
- [Dockerfile Best Practices](https://docs.docker.com/develop/develop-images/dockerfile_best-practices/) — Official guide to writing efficient Dockerfiles
- [Docker Networking](https://docs.docker.com/network/) — Understanding bridge, host, overlay, and other modes
- [Docker Storage: Volumes and Bind Mounts](https://docs.docker.com/storage/) — How data persists in Docker
- [Docker Secrets](https://docs.docker.com/engine/swarm/secrets/) — Securely passing sensitive data to containers
- [OCI Container Image Specification](https://specs.opencontainers.org/) — The open standard behind Docker images and containers

### Services

- [NGINX Documentation](https://nginx.org/en/docs/) — Full NGINX configuration reference
- [NGINX FastCGI Module](https://nginx.org/en/docs/http/ngx_http_fastcgi_module.html) — How NGINX proxies PHP requests via FastCGI
- [WordPress CLI (WP-CLI)](https://wp-cli.org/) — The command-line tool used to automate WordPress installation
- [WordPress Developer Handbook](https://developer.wordpress.org/) — Official WordPress developer reference
- [MariaDB Knowledge Base](https://mariadb.com/kb/en/documentation/) — MariaDB configuration, SQL, and administration
- [PHP-FPM Configuration Reference](https://www.php.net/manual/en/install.fpm.php) — PHP FastCGI Process Manager documentation

### Security and TLS

- [Mozilla SSL Configuration Generator](https://ssl-config.mozilla.org/) — Generates secure NGINX TLS configurations
- [Mozilla TLS Best Practices](https://wiki.mozilla.org/Security/Server_Side_TLS) — Which TLS versions and cipher suites to use
- [Docker Security Overview](https://docs.docker.com/engine/security/) — Security features built into Docker (namespaces, cgroups, capabilities)
- [Linux Namespaces and Container Internals](https://blog.quarkslab.com/) — Deep technical articles on how containers achieve isolation

---

### AI Usage Disclosure

In strict compliance with the project guidelines, AI tools (primarily Google Gemini) were utilized as architectural and debugging assistants. No code or configuration was blindly deployed; every output was audited, manually modified, and verified against the runtime environment.

AI assistance was restricted to the following specific engineering tasks:

- **Scripting & Orchestration Optimization:** Assisted in designing the deterministic startup sequence inside the MariaDB `setup.sh` wrapper, leveraging `mariadb-admin ping` loops to guarantee database stability before executing secondary hooks.
- **Debugging & Permission Diagnostics:** Provided troubleshooting strategies for complex `UID/GID` permission mismatches encountered when mounting local persistent host folders to the container data paths.
- **Configuration Fine-Tuning:** Provided baseline syntax templates for the Nginx server block configurations (handling TLSv1.2/v1.3 protocol limitations) and the PHP-FPM FastCGI pool parameters (`www.conf`).
- **Architectural Analysis & Technical Logic:** Aided in structuring and verifying the technical accuracy of the core system comparisons required by the subject (e.g., memory mechanics of RAMfs for Secrets versus plaintext parameters in Environment Variables).
- **Documentation Engineering:** Assisted in drafting and formatting this `README.md` to ensure complete scannability, structural clarity, and compliance with curriculum evaluation standards.

*All AI-assisted structures were manually verified, tested throughout destructive container lifecycles, and adapted to ensure absolute compliance with the 42 curriculum mandates.*