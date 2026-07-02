This project has been created as part of the 42 curriculum by dlytvync

# Inception

## Project Overview

**Inception** is a system administration project from the 42 curriculum. The objective is to build a small Docker-based infrastructure composed of multiple services running inside isolated containers.

Unlike using pre-built Docker images from Docker Hub, every service must be built from a custom **Dockerfile**. The infrastructure is orchestrated using **Docker Compose**, with persistent data stored inside Docker volumes and sensitive information managed through Docker secrets.

The mandatory services are:

- NGINX with TLSv1.2 or TLSv1.3
- WordPress + PHP-FPM
- MariaDB

---

# What is Docker?

Docker is an open-source platform that allows applications to run inside **containers**.

A container is a lightweight, isolated environment that packages:

- the application
- system libraries
- dependencies
- configuration files
- runtime environment

Because everything is packaged together, the application behaves identically on every machine.

Instead of installing software directly on the host operating system, Docker isolates each service into its own container.

For this project:

- MariaDB runs in one container
- WordPress runs in another container
- NGINX runs in its own container

Each service is independent while still being able to communicate through a Docker network.

---

# What is Docker Compose?

Docker Compose is a tool used to define and manage **multiple Docker containers**.

Rather than manually creating each container, Docker Compose allows the entire infrastructure to be described inside a single configuration file:

```
docker-compose.yml
```

Docker Compose automatically:

- builds Docker images
- creates Docker networks
- creates Docker volumes
- loads environment variables
- mounts Docker secrets
- starts services in the correct order

Instead of running several commands, the whole infrastructure can be started with:

```bash
docker compose up --build
```

---

# Docker vs Docker Compose

| Docker | Docker Compose |
|---------|----------------|
| Builds images | Builds multiple images |
| Runs one container | Runs multiple containers |
| Uses `docker run` | Uses `docker compose up` |
| Containers managed individually | Entire infrastructure managed together |

### Docker example

```bash
docker build -t mariadb .
docker run mariadb

docker build -t wordpress .
docker run wordpress

docker build -t nginx .
docker run nginx
```

### Docker Compose example

```bash
docker compose up --build
```

One command starts the entire infrastructure.

---

# Docker vs Virtual Machine

Although Docker containers and Virtual Machines both provide isolated environments, they work differently.

## Virtual Machine

A Virtual Machine emulates an entire computer.

Each VM contains:

- its own operating system
- kernel
- drivers
- applications

```
Host OS
│
├── Hypervisor
│
├── VM 1
│   ├── Guest OS
│   ├── Libraries
│   └── Application
│
└── VM 2
    ├── Guest OS
    ├── Libraries
    └── Application
```

### Advantages

- Complete isolation
- Can run different operating systems
- High security

### Disadvantages

- Heavy
- Large disk usage
- High RAM usage
- Slow startup

---

## Docker Containers

Containers share the host operating system kernel.

Each container only contains:

- application
- dependencies
- libraries

```
Host OS
│
├── Docker Engine
│
├── MariaDB Container
│
├── WordPress Container
│
└── NGINX Container
```

### Advantages

- Lightweight
- Starts in seconds
- Low memory usage
- Easy deployment
- Easy scaling

### Disadvantages

- Shares host kernel
- Cannot run a completely different operating system

---

# Why Docker for Inception?

Instead of installing MariaDB, NGINX and WordPress directly on the machine, each service is isolated inside its own container.

This approach provides several benefits:

- Independent services
- Better reproducibility
- Easier deployment
- Persistent storage through Docker volumes
- Communication through Docker networks
- Secure credential management using Docker secrets

---

# Project Architecture

```
                    HTTPS
                      │
                      ▼
              +----------------+
              |     NGINX      |
              |   Port :443    |
              +----------------+
                      │
                FastCGI (9000)
                      │
                      ▼
              +----------------+
              |   WordPress    |
              |    PHP-FPM     |
              +----------------+
                      │
                 Port 3306
                      │
                      ▼
              +----------------+
              |    MariaDB     |
              +----------------+

         Docker Network : inception

Volumes
-------
wordpress_data
mariadb_data
```

---

# Project Structure

```
inception/
│
├── Makefile
├── secrets/
│
└── srcs/
    ├── docker-compose.yml
    ├── .env
    │
    └── requirements/
        ├── mariadb/
        │   ├── Dockerfile
        │   ├── conf/
        │   └── tools/
        │
        ├── wordpress/
        │   ├── Dockerfile
        │   ├── conf/
        │   └── tools/
        │
        └── nginx/
            ├── Dockerfile
            ├── conf/
            └── tools/
```

---

# Services

## MariaDB

MariaDB is the relational database used by WordPress.

Responsibilities:

- initialize database
- create WordPress database
- create WordPress user
- store website data

Persistent data is stored inside:

```
mariadb_data
```

---

## WordPress

The WordPress container contains:

- PHP-FPM
- WP-CLI
- WordPress source code

Responsibilities:

- download WordPress
- generate wp-config.php
- install WordPress
- create administrator
- create additional user
- communicate with MariaDB

Persistent files are stored inside:

```
wordpress_data
```

---

## NGINX

NGINX is the web server exposed to the outside world.

Responsibilities:

- HTTPS termination
- SSL certificate
- serve WordPress files
- forward PHP requests to PHP-FPM

Only NGINX exposes a port to the host:

```
443
```

---

# Networks

All services communicate using the Docker bridge network:

```
inception
```

No service is accessible from outside the network except NGINX.

---

# Volumes

The project uses Docker volumes to preserve data after containers are removed.

```
wordpress_data
mariadb_data
```

Without volumes, deleting a container would also delete all website and database data.

---

# Secrets

Sensitive information is stored using Docker Secrets.

Examples:

```
db_root_password
db_password
wp_admin_password
wp_user_password
```

Passwords are mounted inside:

```
/run/secrets/
```

instead of being hardcoded inside images.

---

# Build

Build every image:

```bash
docker compose build
```

Start the infrastructure:

```bash
docker compose up
```

Build and start:

```bash
docker compose up --build
```

Run in background:

```bash
docker compose up -d
```

Stop containers:

```bash
docker compose down
```

Remove containers, networks and volumes:

```bash
docker compose down -v
```

Rebuild from scratch:

```bash
docker compose down -v

docker system prune -af

docker compose up --build
```

---

# Testing

Check running containers:

```bash
docker ps
```

Check logs:

```bash
docker compose logs
```

Access MariaDB:

```bash
docker exec -it mariadb mariadb -u root -p
```

Access WordPress container:

```bash
docker exec -it wordpress sh
```

Verify WordPress installation:

```bash
docker exec wordpress wp core is-installed --allow-root
```

Verify database:

```sql
SHOW DATABASES;
```

---

# Technologies

- Docker
- Docker Compose
- Alpine Linux
- MariaDB
- WordPress
- PHP-FPM
- NGINX
- OpenSSL
- WP-CLI

---

# Conclusion

This project demonstrates how multiple isolated services can work together to form a complete web infrastructure.

By combining Docker containers, Docker Compose, custom images, persistent volumes, secure secrets, and container networking, the infrastructure becomes portable, reproducible, and easy to deploy on any machine supporting Docker.
