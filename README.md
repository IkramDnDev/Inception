*This project has been created as part of the 42 curriculum by idahhan.*

```text
    ____                      __  _             
   /  _/___  ________  ____  / /_(_)___  ____  
   / // __ \/ ___/ _ \/ __ \/ __/ / __ \/ __ \ 
 _/ // / / / /__/  __/ /_/ / /_/ / /_/ / / / / 
/___/_/ /_/\___/\___/ .___/\__/_/\____/_/ /_/  
                   /_/
```
**A secure and minimal web infrastructure, orchestrated with Docker Compose.**

![Docker](https://img.shields.io/badge/Docker-2496ED?style=for-the-badge&logo=docker&logoColor=white)
![NGINX](https://img.shields.io/badge/NGINX-009639?style=for-the-badge&logo=nginx&logoColor=white)
![WordPress](https://img.shields.io/badge/WordPress-21759B?style=for-the-badge&logo=wordpress&logoColor=white)
![MariaDB](https://img.shields.io/badge/MariaDB-003545?style=for-the-badge&logo=mariadb&logoColor=white)
![Debian Linux](https://img.shields.io/badge/Debian_Linux-0D597F?style=for-the-badge&logo=debian-linux&logoColor=white)

</div>


## Table of Contents

- [Description](#description)
  - [Architecture Overview](#architecture-overview)
  - [Project Structure](#project-structure)
- [Instructions](#instructions)
  - [Installation](#installation)
- [Project Description](#project-description)
  - [Virtual Machines vs Docker](#virtual-machines-vs-docker)
  - [Secrets vs Environment Variables](#secrets-vs-environment-variables)
  - [Docker Network vs Host Network](#docker-network-vs-host-network)
  - [Docker Volumes vs Bind Mounts](#docker-volumes-vs-bind-mounts)
- [Resources](#resources)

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
├── Makefile
│   → Automates build, and cleanup of the infrastructure.

├── secrets/
│   → Stores sensitive credentials (not tracked by Git).
│
│   ├── db_password.txt → MariaDB user password
│   ├── db_root_password.txt → MariaDB root password
│   ├── wp_admin_password.txt → WordPress admin password
│   └── wp_user_password.txt → WordPress user password

└── srcs/
    ├── .env → Environment configuration variables
    ├── docker-compose.yml → Defines and orchestrates all services
    └── requirements/
        ├── nginx/
        │   ├── Dockerfile → Builds NGINX with TLS support
        │   └── conf/nginx.conf → Reverse proxy configuration
        │
        ├── wordpress/
        │   ├── Dockerfile → Builds WordPress + PHP-FPM
        │   └── tools/setup.sh → Installs and configures WordPress
        │
        └── mariadb/
            ├── Dockerfile → Builds MariaDB image
            └── tools/setup.sh → Initializes database and users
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

Docker is an open-source containerization platform designed to package applications and their entire runtime dependencies into isolated, immutable environments called containers. In this project, Docker is utilized to decouple our web infrastructure from the host operating system's configuration, ensuring that Nginx, WordPress, and MariaDB run identically regardless of the underlying machine. By forcing us to build each service from a minimal Debian Bullseye base layer rather than relying on automated pre-built stacks, Docker provides granular control over system daemons, user privileges, and structural ports. This approach guarantees complete environment consistency, rapid deployment, and a minimized security attack surface—all while adhering to strict architectural isolation guidelines that separate execution logic, network routing, and data persistence.

### ◦ Virtual Machines vs. Docker

To understand the core architectural choices of this project, it is essential to analyze how virtualization differs from containerization. 

**Virtual Machines (VMs)** rely on hardware-level virtualization managed by a Hypervisor (such as VirtualBox or VMware). Each VM emulates an entire physical computer, meaning it must include a complete guest operating system, virtual device drivers, and a standalone kernel. Because the guest kernel must initialize virtual hardware tables and manage its own memory stacks, VMs incur immense resource overhead (consuming gigabytes of RAM and disk space) and suffer from slow boot times.

**Docker**, on the other hand, utilizes OS-level containerization. Instead of emulating hardware, Docker shares the host machine's Linux kernel directly. It achieves strict process isolation using native kernel features: **Namespaces** (to isolate networks, processes, mount points, and users) and **Control Groups (cgroups)** (to meter and limit resource usage like CPU and RAM). Containers contain only the application binaries, configuration files, and libraries needed to run the daemon, making them extremely lightweight, efficient, and capable of booting in milliseconds.

For this infrastructure, Docker allows us to run Nginx, WordPress, and MariaDB in complete isolation from each other on a single Debian host without the crippling performance penalties of running three separate virtual operating systems.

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

### ◦ Secrets vs. Environment Variables

Managing sensitive configuration data requires a strict balance between flexibility and data security, highlighting a critical architectural distinction between environment variables and runtime secrets.

**Environment Variables (`.env`)** are highly dynamic key-value pairs injected directly into the container's environment space at runtime. They are ideal for non-sensitive operational parameters such as the domain name (`WP_URL=idahhan.42.fr`), database names, or application titles. However, they are fundamentally insecure for cryptographic keys or database credentials. Environment variables are stored in plaintext within the system memory, are inherited by child processes, and remain permanently exposed to any user with system-level terminal access via standard debugging utilities like `docker inspect` or the container-internal `env` command.

**Docker Secrets**, conversely, are engineered explicitly to handle highly sensitive data like root passwords or private SSL keys. In a production mesh or localized setup, secrets are securely read by the container runtime engine and mounted exclusively as temporary, in-memory files (stored within a specialized RAMfs mount point at `/run/secrets/<secret_name>`). Because these secrets exist entirely in volatile RAM inside the container, they never touch the non-volatile container storage layers, cannot be leaked through image layer history, and instantly vanish from the system if the container daemon drops or stops. 

For this project, isolating deployment credentials into explicit secret boundaries safeguards our relational database credentials from unauthorized process manipulation and container inspection logs.

| Feature | Environment Variables (`.env`) | Docker Secrets |
| :--- | :--- | :--- |
| **Primary Use Case** | Non-sensitive application configs (URLs, names, paths) | Sensitive production data (mots de passe, certificates, private keys) |
| **Storage Location** | Plaintext system environment memory block | Volatile in-memory file system (`RAMfs` at `/run/secrets/`) |
| **Security Exposure** | Highly vulnerable; visible in `docker inspect` and logs | Deeply secured; encapsulated inside the process namespace |
| **Persistence Type** | Static string bound to the container runtime state | Temporary stream that completely unmounts when stopped |
| **Access Control** | Readily accessible to any sub-process or command | Restricted to specific services explicitly granted access in YAML |
| **Git Leakage Risk** | High; easily committed via text parameters if un-ignored | Non-existent; references point to isolated local text assets |