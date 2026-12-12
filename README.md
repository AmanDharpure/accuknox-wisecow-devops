# 🐄 Wisecow: AccuKnox DevOps Trainee Practical Assessment

[![CI/CD](https://github.com/AmanDharpure/accuknox-wisecow-devops/actions/workflows/ci-cd.yml/badge.svg)](https://github.com/AmanDharpure/accuknox-wisecow-devops/actions/workflows/ci-cd.yml)
[![License](https://img.shields.io/badge/license-Apache--2.0-blue.svg)](LICENSE)
![Docker](https://img.shields.io/badge/Docker-Ubuntu_22.04-2496ED?logo=docker&logoColor=white)
![Kubernetes](https://img.shields.io/badge/Kubernetes-K3s-326CE5?logo=kubernetes&logoColor=white)
![GitHub Actions](https://img.shields.io/badge/CI%2FCD-GitHub_Actions-2088FF?logo=githubactions&logoColor=white)

End-to-end DevOps implementation for the **Wisecow** application: containerization, Kubernetes deployment on **K3s (AWS EC2)**, TLS/HTTPS via **Traefik Ingress**, an automated **GitHub Actions** CI/CD pipeline, and **Bash monitoring scripts** for system and application health.

---

## 📑 Table of Contents

- [Overview](#-overview)
- [Architecture](#-architecture)
- [Repository Structure](#-repository-structure)
- [Prerequisites](#-prerequisites)
- [Problem Statement 1: Deployment & CI/CD](#-problem-statement-1-wisecow-deployment--cicd)
  - [Run Locally with Docker](#1-run-locally-with-docker)
  - [Deploy to Kubernetes (K3s)](#2-deploy-to-kubernetes-k3s)
  - [Enable TLS / HTTPS](#3-enable-tls--https)
  - [CI/CD Pipeline](#4-cicd-pipeline)
- [Problem Statement 2: Monitoring Scripts](#-problem-statement-2-bash-monitoring-scripts)
- [Proof of Deployment](#-proof-of-deployment)
- [Troubleshooting](#-troubleshooting)
- [License](#-license)

---

## 🔎 Overview

**Wisecow** is a small Bash web application that serves a random `fortune` quote rendered by `cowsay` on port **4499**. This repository packages it as a production-style deployment:

| Area | Implementation |
|------|----------------|
| Containerization | `Dockerfile` on `ubuntu:22.04` |
| Orchestration | K3s on an AWS EC2 instance |
| Ingress & TLS | Traefik Ingress terminating HTTPS on port 443 |
| CI/CD | GitHub Actions: build, push to GHCR, rollout restart over SSH |
| Monitoring | Two Bash scripts for system and application health |

---

## 🏗 Architecture

```mermaid
flowchart LR
    Dev[Developer] -->|git push to main| GH[GitHub Repository]
    GH --> GA[GitHub Actions]
    GA -->|build & push| GHCR[(GHCR Image Registry)]
    GA -->|SSH: kubectl rollout restart| K3S

    subgraph EC2[AWS EC2 / K3s Cluster]
        K3S[Deployment: wisecow-deployment]
        SVC[Service: wisecow-service<br/>ClusterIP]
        ING[Traefik Ingress<br/>wisecow-ingress :443 TLS]
        SEC[[Secret: wisecow-tls]]
        ING --> SVC --> K3S
        SEC -.-> ING
    end

    GHCR -->|image pull| K3S
    User[User / Browser] -->|HTTPS| ING
```

---

## 📁 Repository Structure

```
.
├── .github/workflows/ci-cd.yml      # CI/CD: build, push to GHCR, rollout on K3s
├── k8s/wisecow-k8s.yaml             # Deployment, ClusterIP Service & Traefik TLS Ingress
├── scripts/
│   ├── system_health_monitor.sh     # Monitors CPU, memory, disk & top processes
│   └── app_health_checker.sh        # Checks HTTP/HTTPS uptime & status codes
├── screenshots/                     # Proof-of-deployment screenshots
├── Dockerfile                       # Ubuntu 22.04 image for Wisecow
├── .dockerignore                    # Excludes non-runtime files from build context
├── wisecow.sh                       # Wisecow Bash web app (port 4499)
└── LICENSE                          # Apache-2.0
```

---

## ✅ Prerequisites

| Tool | Purpose |
|------|---------|
| Docker | Build and run the container locally |
| K3s (or any Kubernetes cluster) | Deploy the app |
| `kubectl` | Interact with the cluster |
| `openssl` | Generate a TLS certificate |
| `curl`, `bash` | Used by the monitoring scripts |
| AWS EC2 instance (Ubuntu) | Hosts the K3s cluster. Open ports **22**, **80**, **443** in the security group |

---

## 🚀 Problem Statement 1: Wisecow Deployment & CI/CD

### 1. Run Locally with Docker

The image installs `fortune-mod`, `cowsay`, and `netcat-openbsd`, sets `PATH` to include `/usr/games`, and exposes port **4499**.

```bash
# Clone
git clone https://github.com/AmanDharpure/accuknox-wisecow-devops.git
cd accuknox-wisecow-devops

# Build
docker build -t wisecow:local .

# Run
docker run -d --name wisecow -p 4499:4499 wisecow:local

# Test
curl http://localhost:4499
```

Or pull the prebuilt image:

```bash
docker run -d -p 4499:4499 ghcr.io/amandharpure/accuknox-wisecow-devops:latest
```

### 2. Deploy to Kubernetes (K3s)

**Install K3s** on the EC2 instance (skip if already installed):

```bash
curl -sfL https://get.k3s.io | sh -
sudo kubectl get nodes
```

**Apply the manifest.** It creates the Deployment, the `wisecow-service` ClusterIP Service, and the `wisecow-ingress` Traefik Ingress:

```bash
kubectl apply -f k8s/wisecow-k8s.yaml
kubectl get pods,svc,ingress
```

### 3. Enable TLS / HTTPS

The Ingress terminates TLS on port **443** using the Kubernetes secret `wisecow-tls`.

**Create a self-signed certificate** (replace `<YOUR_DOMAIN_OR_IP>` with your host):

```bash
openssl req -x509 -nodes -days 365 -newkey rsa:2048 \
  -keyout tls.key -out tls.crt \
  -subj "/CN=<YOUR_DOMAIN_OR_IP>/O=wisecow"

kubectl create secret tls wisecow-tls --cert=tls.crt --key=tls.key
```

**Verify:**

```bash
curl -k https://<YOUR_DOMAIN_OR_IP>
```

> `-k` is needed for self-signed certificates. For a trusted certificate, use cert-manager with Let's Encrypt.

### 4. CI/CD Pipeline

**Workflow:** [`.github/workflows/ci-cd.yml`](.github/workflows/ci-cd.yml)

On every push to `main`, the pipeline:

1. Checks out the code.
2. Logs in to **GitHub Container Registry (GHCR)**.
3. Builds the Docker image and pushes it to `ghcr.io/amandharpure/accuknox-wisecow-devops:latest`.
4. Connects to the EC2 host over **SSH** and runs `kubectl rollout restart deployment wisecow-deployment`.

**Required repository secrets** (*Settings → Secrets and variables → Actions*). Adjust these names to match your workflow file:

| Secret | Description |
|--------|-------------|
| `EC2_HOST` | Public IP or DNS of the EC2 instance |
| `EC2_USER` | SSH username (e.g. `ubuntu`) |
| `EC2_SSH_KEY` | Private SSH key used to connect |


---

## 📊 Problem Statement 2: Bash Monitoring Scripts

Two Bash scripts are implemented to monitor system resources and application availability.

Make the scripts executable:

```bash
chmod +x scripts/*.sh
```

### 1. System Health Monitor

**Script:** `scripts/system_health_monitor.sh`

Monitors the following system resources:

- **CPU Usage:** Calculates CPU utilization and alerts when it exceeds 80%.
- **Memory Usage:** Calculates memory utilization and alerts when it exceeds 80%.
- **Disk Usage:** Checks root filesystem usage and alerts when it exceeds 80%.
- **Running Processes:** Counts running processes and alerts when the count exceeds 300.

**Run the script:**

```bash
./scripts/system_health_monitor.sh
```

**Sample output:**

```text
==================================
       SYSTEM HEALTH REPORT
==================================
CPU Usage: 2%
Memory Usage: 7%
Disk Usage: 1%
Running Processes: 30
==================================
       MONITORING COMPLETED
==================================
```

### 2. Application Health Checker

**Script:** `scripts/app_health_checker.sh`

Checks application availability using `curl` and HTTP response status codes.

The target URL is configured using the `URL` variable inside the script. Update it to your application URL before running.

**HTTP status interpretation:**

| HTTP Status | Result |
|---|---|
| 200–399 | UP |
| Other status codes or connection failure | DOWN |

**Run the script:**

```bash
./scripts/app_health_checker.sh
```

**Sample output:**

```text
Application Status: UP
HTTP Status Code: 200
```

### Scheduling with Cron

Both scripts can be scheduled to run automatically every five minutes:

```bash
*/5 * * * * /path/to/scripts/system_health_monitor.sh
*/5 * * * * /path/to/scripts/app_health_checker.sh
```

Replace `/path/to/` with the actual absolute path to your project directory.



## 📸 Proof of Deployment

| # | Evidence | Screenshot |
|---|----------|------------|
| 1 | Kubernetes pods, service & TLS ingress (K3s) | `screenshots/<<img width="1917" height="712" alt="Screenshot 2026-12-10 211728" src="https://github.com/user-attachments/assets/2c6b52ce-e018-4876-8592-cca0db474e8a" />
>.png` |
| 2 | Wisecow running over HTTPS | `screenshots/<<img width="1291" height="796" alt="Screenshot 2026-12-10 211757" src="https://github.com/user-attachments/assets/ee1fb6be-f165-4957-927d-8352cea13a12" />
>.png` |
| 3 | Successful GitHub Actions CI/CD run | `screenshots/<<img width="1831" height="902" alt="Screenshot 2026-12-10 211914" src="https://github.com/user-attachments/assets/c4595b59-b3b2-474f-aac9-47508e7134a7" />
>.png` |
| 4 | System & application health monitoring scripts | `screenshots/<<img width="1846" height="821" alt="Screenshot 2026-12-10 211833" src="https://github.com/user-attachments/assets/4311a5e0-60a3-4d43-9b37-09027fdcd1c4" />
>.png` |


---

## 🛠 Troubleshooting

| Problem | Fix |
|---------|-----|
| `cowsay` / `fortune` not found in container | Confirm `ENV PATH="/usr/games:${PATH}"` is set in the Dockerfile |
| Pod stuck in `ImagePullBackOff` | Make the GHCR package public, or create an `imagePullSecret` |
| HTTPS certificate warning | Expected with self-signed certs; use `curl -k` or cert-manager |
| Ingress returns 404 | Check the Ingress host/path and that `wisecow-service` has endpoints (`kubectl get endpoints`) |
| CI/CD SSH step fails | Verify `EC2_*` secrets and that port 22 is open in the security group |
| Can't reach the app from outside | Open ports 80/443 in the EC2 security group |

---

## 📜 License

Distributed under the **Apache-2.0** License. 

---

**Author:** [Aman Dharpure](https://github.com/AmanDharpure)
