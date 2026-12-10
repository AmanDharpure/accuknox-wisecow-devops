# AccuKnox DevOps Trainee Practical Assessment

Complete implementation of the **Wisecow** application containerization, Kubernetes deployment (K3s on AWS EC2), automated GitHub Actions CI/CD pipeline, TLS/HTTPS Ingress configuration, and Linux system/application monitoring scripts.

## Repository Structure

```text
.
├── .github/workflows/ci-cd.yml      # Automated CI/CD: Build, Push to GHCR & Rollout on K3s
├── k8s/wisecow-k8s.yaml             # Kubernetes Deployment, ClusterIP Service & Traefik TLS Ingress
├── scripts/
│   ├── system_health_monitor.sh     # Problem 2 (Task 1): Monitors CPU, Memory, Disk & processes
│   └── app_health_checker.sh        # Problem 2 (Task 2): Checks HTTP/HTTPS uptime & status codes
├── screenshots/                     # Proof-of-deployment screenshots
├── Dockerfile                       # Ubuntu 22.04 container image for Wisecow
├── .dockerignore                    # Excludes non-runtime files from Docker build context
└── wisecow.sh                       # Wisecow Bash web application (port 4499)

Problem Statement 1: Wisecow Deployment & CI/CD
Dockerization (Dockerfile): Built on ubuntu:22.04 with fortune-mod, cowsay, and netcat-openbsd, configuring ENV PATH="/usr/games:${PATH}" and exposing port 4499.

Kubernetes & TLS/HTTPS (k8s/wisecow-k8s.yaml): Deployed on K3s (AWS EC2) with a ClusterIP Service (wisecow-service) and Traefik Ingress (wisecow-ingress) terminating TLS/HTTPS on port 443 via Kubernetes secret wisecow-tls.

Automated CI/CD (.github/workflows/ci-cd.yml): Automatically builds and pushes the image to GHCR (ghcr.io/amandharpure/accuknox-wisecow-devops:latest) on every push to main and triggers kubectl rollout restart deployment wisecow-deployment over SSH.

Problem Statement 2: Bash Monitoring Scripts
scripts/system_health_monitor.sh: Monitors CPU, memory, root disk usage, and top CPU-consuming processes against an 80% threshold and logs alerts to /tmp/system_health.log.

scripts/app_health_checker.sh: Checks HTTP/HTTPS application health via status codes (200–399 = UP, otherwise DOWN).

Proof of Deployment (Screenshots)
1. Kubernetes Pods, Service & TLS Ingress (K3s)
2. Wisecow Running Over HTTPS
3. Automated GitHub Actions CI/CD Pipeline
4. System & Application Health Monitoring Scripts
