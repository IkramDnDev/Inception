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
![Alpine Linux](https://img.shields.io/badge/Debian_Linux-0D597F?style=for-the-badge&logo=alpine-linux&logoColor=white)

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

## Instructions

