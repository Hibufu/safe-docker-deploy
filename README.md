# Safe Docker Deploy

Automated Docker deployment on Debian with health checks, rollback, modular Bash scripts, and operational documentation.

This project is a small DevOps-oriented lab designed to demonstrate a simple but reliable deployment workflow: installation, deployment, validation, logging, and rollback.

## Project goals

- Automate Docker installation in an idempotent way
- Deploy a containerized web service with Docker Compose
- Run a health check after deployment
- Provide a safe rollback procedure
- Offer a single orchestration entry point
- Produce readable output and usable logs

## Tech stack

- Debian
- Bash
- Docker
- Docker Compose
- Nginx

## Project structure

```text
.
├── docker/
│   ├── docker-compose.yml
│   └── site/
├── docs/
│   └── runbook.md
├── logs/
├── scripts/
│   ├── deploy_stack.sh
│   ├── docker_user.sh
│   ├── healthcheck.sh
│   ├── install_docker.sh
│   ├── lib.sh
│   ├── rollback.sh
│   └── run_all.sh
└── README.md
```

## Features

- Modular Bash scripts
- End-to-end deployment workflow
- Health check after deployment
- Controlled rollback
- Human-readable CLI output
- Log generation for troubleshooting
- `--no-color` mode for CI or plain logs

## Prerequisites

- Debian-based Linux system
- Bash
- Internet access
- Sudo privileges
- Docker not required beforehand if using the full orchestration script

## Quick start

Clone the repository:

```bash
git clone https://github.com/Hibufu/safe-docker-deploy.git
cd safe-docker-deploy
```

Make scripts executable:

```bash
chmod +x scripts/*.sh
```

Run the full workflow:

```bash
cd scripts
./run_all.sh
```

Run without colors:

```bash
./run_all.sh --no-color
```

## Manual usage

Install Docker:

```bash
cd scripts
./install_docker.sh
```

Deploy the stack:

```bash
./deploy_stack.sh
```

Run the health check:

```bash
./healthcheck.sh
```

Run the rollback:

```bash
./rollback.sh
```

## What the workflow does

The full orchestration script performs the following steps:

1. Install Docker if needed
2. Prepare the Docker user context
3. Deploy the application stack
4. Verify service availability with a health check
5. Roll back safely if needed

## Logging

Execution logs are written locally for troubleshooting purposes.

Examples:
- `logs/install_docker.log`
- `logs/deploy_stack.log`
- `logs/healthcheck.log`
- `logs/rollback.log`

## Documentation

Operational documentation is available in `docs/runbook.md`.

## DevOps concepts demonstrated

- Idempotent scripting
- Deployment automation
- Service validation
- Controlled rollback
- Modular script design
- Operational logging
- Basic runbook documentation

## Limitations

- Designed for Debian-based systems
- Intended as a lab / learning project
- Focused on a simple single-stack deployment scenario
- Not intended for production use as-is

## Author

Seb  
TSSR graduate building hands-on Linux and DevOps projects  
Project built for learning and portfolio purposes

