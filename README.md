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
  - [Execution](#execution)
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
**Step 2 — Add your domain to `/etc/hosts`**

To access the website using your custom domain, map it to your local machine by editing the `/etc/hosts` file:

```bash
sudo nano /etc/hosts
```
Add the following line:
```bash
127.0.0.1    <your_login>.42.fr
```
### Step 3 — Create your secrets

Create the required secret files inside the `secrets/` directory. Each file must contain only the corresponding password:

```bash
mkdir -p secrets
echo "your_db_password" > secrets/db_password.txt
echo "your_db_root_password" > secrets/db_root_password.txt
echo "your_wp_admin_password" > secrets/wp_admin_password.txt
echo "your_wp_user_password" > secrets/wp_user_password.txt
```
> Make sure `secrets/` is listed in `.gitignore`. These files must **never** be committed or pushed to any remote repository.
