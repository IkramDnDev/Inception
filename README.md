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

## Architecture Overview

The entire infrastructure is deployed inside a dedicated Docker bridge network, ensuring that all services communicate internally without being directly exposed to the host machine (except for the entry point).

Only one service is publicly accessible: **NGINX**, which acts as the secure gateway of the system. All external HTTPS requests first arrive at NGINX on port 443. From there, traffic is routed internally depending on the type of request.

The communication between services follows a strict and controlled flow:

**Communication flow:**

1. A user sends an HTTPS request to the domain `https://idahhan.42.fr`
2. NGINX receives the request on port `443` and handles TLS encryption/decryption
3. If the request targets a dynamic PHP resource, NGINX forwards it to WordPress via FastCGI (port `9000`)
4. WordPress processes the request using PHP-FPM and determines if database access is required
5. If needed, WordPress queries MariaDB on port `3306` to retrieve or store data
6. MariaDB responds with the requested information
7. WordPress generates the final HTML response
8. NGINX sends the response back to the client

---

### System Architecture Diagram
```
[ WWW / Browser ]
               │
               │ Port 443 (HTTPS / TLS)
               ▼
┌────────────────────────────────────────────────────────┐
│                     COMPUTER HOST                      │
│                                                        │
│  ┌──────────────────────────────────────────────────┐  │
│  │                  DOCKER NETWORK                  │  │
│  │                                                  │  │
│  │  ┌────────────┐      3306      ┌──────────────┐  │  │
│  │  │ Container  │◄──────────────►│  Container   │  │  │
│  │  │    MariaDB │                │  WordPress   │  │  │
│  │  └──────┬─────┘                └──────┬───────┘  │  │
│  │         │                             │          │  │
│  │         │                             │ 9000     │  │
│  │         │                             │ (FastCGI)│  │
│  │         │                             ▼          │  │
│  │         │                      ┌──────────────┐  │  │
│  │         │                      │  Container   │  │  │
│  │         │                      │    NGINX     │  │  │
│  │         │                      └──────┬───────┘  │  │
│  └─────────┼─────────────────────────────┼──────────┘  │
│            │                             │             │
│            ▼                             ▼             │
│       ┌─────────┐                   ┌─────────┐        │
│       │ Volume  │                   │ Volume  │        │
│       │   DB    │                   │   WP    │        │
│       └─────────┘                   └─────────┘        │
└────────────────────────────────────────────────────────┘

Legend:
  └───► : Data Flow / Network Link
  ───┬─ : Volume Mount (Persistence)
```
## Instructions

