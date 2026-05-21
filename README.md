# omer-lab: GitOps Kubernetes Cluster & Unified Home Server 🏠 

<p align="center">
  <a href="https://fluxcd.io/"><img src="https://img.shields.io/badge/GitOps-Flux%20CD%20v2-8A2BE2?style=for-the-badge&logo=flux" alt="GitOps" /></a> &nbsp;
  <a href="https://k3s.io/"><img src="https://img.shields.io/badge/Orchestrator-k3s-blue?style=for-the-badge&logo=kubernetes" alt="Kubernetes" /></a> &nbsp;
  <a href="https://cloudnativepg.io/"><img src="https://img.shields.io/badge/Database-CloudNativePG-336791?style=for-the-badge&logo=postgresql" alt="Database" /></a>
  <br>
  <a href="https://tailscale.com/"><img src="https://img.shields.io/badge/Overlay%20VPN-Tailscale-E05A47?style=for-the-badge&logo=tailscale" alt="Network" /></a> &nbsp;
  <a href="https://github.com/getsops/sops"><img src="https://img.shields.io/badge/Secrets-SOPS%20%2B%20age-brightgreen?style=for-the-badge" alt="Secrets" /></a> &nbsp;
  <a href="https://github.com/acouvreur/sablier"><img src="https://img.shields.io/badge/Scale%20To%20Zero-Sablier-orange?style=for-the-badge" alt="Dynamic Scaling" /></a>
</p>

![Homepage Dashboard](assets/homepage.png)

This repository hosts the **declarative GitOps source-of-truth** for my Kubernetes (`k3s`) cluster and unified home server environment. Designed as a production-grade playground for Cloud, SRE, and Platform Engineering, the setup combines host-level reverse proxying, DNS management, and Kubernetes GitOps automation. All core services and platform infrastructures are packaged and deployed using **Helm Charts**, managed via Terraform during bootstrapping and continuously reconciled by Flux CD.

---

## ⚙️ Host Hardware Specifications
To ground the architectural decisions (specifically around scale-to-zero resource optimization), here is the physical hardware profile of the single-node server:
*   **CPU:** 4 Cores, 8 Threads @ 3.60GHz
*   **RAM:** 16 GB DDR4 Non-ECC RAM
*   **Storage Tiering:**
    *   **Tier 1 (Fast SSD):** 250 GB NVMe SSD (System OS + database WAL files and high-IOPS applications mapped to `local-ssd`)
    *   **Tier 2 (Bulk HDD):** 1 TB SATA HDD (Bulk storage, backups, and Nextcloud files mapped to `local-hdd`)

---

## 📂 Repository Directory Layout
To navigate the declarative infrastructure configurations, here is the map of our GitOps repository:

```plaintext
homelab-gitops/
├── .gitea/                  # Gitea server configurations & Git hooks
├── Dockerfiles/             # Custom container builds (e.g., custom Anki sync image)
├── apps/                    # Tenant workloads and user-facing applications
│   ├── anki/                # Anki Card Sync Server
│   ├── hindsight/           # Hindsight AI Memory Engine
│   └── ...                  # Nextcloud, Home Assistant, Vaultwarden, Stirling PDF, etc.
├── assets/                  # Media assets and screenshots (e.g., homepage layout)
├── clusters/                # GitOps cluster environments
│   └── homelab/             # Target environment entrypoint for Flux CD
│       ├── flux-system/     # Flux CD custom sync manifests
│       ├── apps.yaml        # Flux Kustomization mapping the apps directory
│       └── infrastructure.yaml # Flux Kustomization mapping the infrastructure directory
├── infrastructure/          # Platform controllers & cluster-wide capabilities
│   ├── cert-manager/        # TLS certificate solvers
│   ├── cloudnativepg/       # PostgreSQL Operator and database cluster definition
│   ├── storage/             # Custom local storage provisioners (SSD & HDD)
│   ├── tailscale/           # VPN client for node overlay networking
│   └── traefik/             # Ingress controller and routing middlewares
└── terraform/               # Bootstrap-phase Terraform plans
    ├── providers.tf         # Module-level backend settings & provider versions
    ├── main.tf              # Gitea repository generation & Flux bootstrapping resource
    └── variables.tf         # Configurable parameters (ports, storage, credentials)
```

---

## 🚀 Bootstrapping & Recovery Process
To restore the entire cluster state from scratch on a clean, empty server:

1. **Install k3s**: Install the base lightweight Kubernetes distribution. We disable the default Traefik and local storage provider to manage them declaratively via Flux:
   ```bash
   curl -sfL https://get.k3s.io | sh -s - --disable traefik --disable local-storage
   ```
2. **Inject the Decryption Key**: Before Flux can decrypt any SOPS secrets, inject your age private key into the cluster:
   ```bash
   kubectl create namespace flux-system
   kubectl create secret generic sops-age \
     --namespace=flux-system \
     --from-file=age.agekey=/path/to/your/age.key
   ```
3. **Bootstrap via Terraform**: Run the Terraform configuration to deploy Gitea and Traefik (using their official **Helm Charts**), configure the repository, and bootstrap Flux CD:
   ```bash
   cd terraform/
   terraform init
   terraform apply -var="gitea_admin_password=your_secure_password" -var="postgre_password=your_db_password"
   ```
4. **Reconcile**: Push this repository's contents to your self-hosted Gitea. Flux CD will automatically detect the changes and reconcile all namespaces, custom storage classes, database operators, and application workloads.

---

## 🛠️ Infrastructure Pillars & Architectural Rationale

*   **Unified Ingress & Reverse Proxying (`Nginx` + `Traefik`)**:
    *   *System-Wide Routing:* A host-level Nginx reverse proxy sits at the entrypoint of the server, proxying traffic to host-level management applications as well as routing Kubernetes-bound domains to the Traefik Ingress Controller inside the `k3s` cluster.
*   **Safe local DNS Sinkhole (`AdGuard Home`)**:
    *   *DNS & Domain Management:* AdGuard Home serves as the central DNS resolver for my network. It enforces DNS-level security, ad-blocking, and maps local domains (e.g., `*.omer-lab.com`) to the host reverse proxy.
*   **GitOps Reconciliation (`Flux CD v2`)**: 
    *   *Reconciliation:* Changes pushed to my self-hosted Git repository are automatically detected and reconciled by Flux CD within minutes.
    *   *Helm Integration:* Workloads and controller dependencies (Nextcloud, Vaultwarden, tailscale, cert-manager, etc.) are declared as `HelmRelease` resources, leveraging **Helm Charts** for clean packaging and upgrades.
    *   *Efficiency:* Flux CD's micro-controller architecture consumes less than 150MB of RAM, making it optimal for my resource-constrained node.
*   **Database Management via Operators (`CloudNativePG`)**:
    *   *Operator Patterns:* Instead of deploying basic PostgreSQL Helm charts, CloudNativePG (PostgreSQL Operator) manages replication lag, automates failovers, schedules physical/logical backups, and executes rolling database upgrades.
*   **Selective Resource Optimization (`Sablier` Scale-to-Zero)**:
    *   *Tailored Scaling:* To conserve RAM, Sablier scale-to-zero is configured **only** for resource-heavy, ephemeral Kubernetes workloads (such as Stirling PDF and Paperless-ngx). Critical 24/7 services (Gitea, Nextcloud, Home Assistant, Gotify) bypass Sablier entirely to guarantee instant response.
*   **Declarative Secrets Operations (`SOPS` + `age`)**:
    *   Sensitive credentials and API keys are stored encrypted in Git using SOPS, decrypted in-memory by Flux using in-cluster `age` keys.
*   **Tuned Cluster & Host Observability (`kube-prometheus-stack` + `k9s` / `Beszel` + `Cockpit` + `Portainer`)**:
    *   *Kubernetes Observability:* Deploys `kube-prometheus-stack` for cluster metrics collection and Grafana dashboard visualization, hard-capped at 1.5GB RAM with scrape intervals relaxed to 30s to respect host resource limits. Real-time cluster debugging and management is performed using the `k9s` CLI interface.
    *   *Host & System Monitoring:* Uses `Cockpit` for host OS-level management, `Portainer` for graphical Docker container admin, and `Beszel` as a lightweight CPU/RAM/Disk monitoring hub.

---

## 🗺️ System Architecture & Traffic Flow

The following Mermaid diagram outlines how DNS query resolution, Nginx host reverse proxying, selective Sablier scale-to-zero middleware routing, and backend databases interact:

```mermaid
graph TD
    %% User Access
    User["User / Client"] -->|1. Resolve DNS| AdGuard["AdGuard Home Local DNS / Domain Config"]
    User -->|2. HTTP/HTTPS Traffic| Nginx["Nginx Reverse Proxy Host"]
    
    %% Nginx Routing Decisions
    Nginx -->|Proxy Pass Host Port| HostApps["Host System Apps<br>Homepage, Cockpit, Portainer, Beszel"]
    Nginx -->|Proxy Pass NodePort| Traefik["Traefik Ingress Controller k3s"]
    
    %% Kubernetes Cluster Internals
    subgraph K8s [k3s Kubernetes Cluster]
        %% Route to Ephemeral Apps (Scale to Zero)
        Traefik -->|Sablier Middleware Routing| Sablier["Sablier Middleware"]
        Sablier -->|Scale 0 to 1 on Request| EphemeralPods["Ephemeral Pods<br>Stirling PDF, Paperless-ngx"]
        
        %% Route to Critical/Stateful Apps
        Traefik -->|Direct Routing| CriticalPods["Critical Services<br>Gitea, Nextcloud, Home Assistant, Gotify, etc."]
        
        %% Database & Volumes
        CriticalPods -->|Postgres Connection| CNPG["CloudNativePG Cluster"]
        CriticalPods -.->|PVC| SC_SSD["local-ssd StorageClass"]
        CriticalPods -.->|PVC| SC_HDD["local-hdd StorageClass"]
        CNPG -.->|PVC| SC_HDD
    end
    
    %% Disk Mappings
    SC_SSD -->|NVMe SSD| SSD["SSD Mount /var/lib/rancher/k3s/storage"]
    SC_HDD -->|1TB HDD| HDD["HDD Mount /mnt/hdd/k3s"]
```

---

## 📋 Host & Cluster Workload Portfolio
A host-based **Homepage** connects all system-level administration interfaces and Kubernetes applications. The total portfolio is partitioned as follows:

### ☸️ Kubernetes Services (k3s / Flux CD)

<div style="overflow-x: auto;">

| Application | Storage Tier | Primary Purpose & Features |
| :--- | :--- | :--- |
| **Gitea** <br> <sub>Namespace: `gitea`</sub> | `local-ssd` | Self-hosted Git server hosting this GitOps source-of-truth. |
| **Gitea Actions** <br> <sub>Namespace: `gitea-actions`</sub> | `local-hdd` | CI/CD runner container with DIND sidecar and trust store for local root CAs. |
| **Nextcloud** <br> <sub>Namespace: `nextcloud`</sub> | `local-hdd` | Self-hosted cloud storage with CalDAV/CardDAV redirection middlewares. |
| **Vaultwarden** <br> <sub>Namespace: `vaultwarden`</sub> | `local-hdd` | Safe password manager backed by CloudNativePG. |
| **Paperless-ngx** <br> <sub>Namespace: `paperless`</sub> | `local-hdd` | Document management system with OCR pipeline (Sablier scaled). |
| **Home Assistant** <br> <sub>Namespace: `home-assistant`</sub> | `local-ssd` | Home automation broker utilizing HostNetwork for local IoT discovery. |
| **Anki Sync Server** <br> <sub>Namespace: `anki`</sub> | `local-ssd` | SQLite card database sync host (volume mounted at `/anki_data`). |
| **Stirling PDF** <br> <sub>Namespace: `stirling-pdf`</sub> | `local-hdd` | Multi-functional PDF utility (Sablier scaled). |
| **Gotify** <br> <sub>Namespace: `gotify`</sub> | `local-ssd` | Real-time notification server for scripts and cluster event alerts. |
| **Collabora Online** <br> <sub>Namespace: `collabora`</sub> | `local-hdd` | Office document editor integrated directly into Nextcloud instances. |
| **Anytype Sync** <br> <sub>Namespace: `anytype`</sub> | `local-hdd` | Decentralized note-taking synchronizer node. |
| **Hindsight** <br> <sub>Namespace: `hindsight`</sub> | `local-hdd` | Personal knowledge base search engine querying PostgreSQL (AI memory). |
| **Job Dashboard** <br> <sub>Namespace: `job-scraper`</sub> | `local-hdd` | UI displaying scraped and processed engineering job opportunities. |
| **pgAdmin** <br> <sub>Namespace: `pgadmin`</sub> | `local-ssd` | Visual administration dashboard for our PG database cluster. |
| **Prometheus & Grafana** <br> <sub>Namespace: `monitoring`</sub> | `local-ssd` | Tuned cluster monitoring and visualization stack (Alertmanager disabled, 1.5GB RAM cap). |

</div>

### 🖥️ Host Services & Docker Containers

<div style="overflow-x: auto;">

| Application | Type / Runtime | Primary Purpose & Features |
| :--- | :--- | :--- |
| **Homepage** | Host Service | Dashboard serving as a landing portal for all host and k3s services. |
| **AdGuard Home** | Host Service | Local DNS safety, ad-filtering, and network-wide domain configuration. |
| **Nginx** | Host Service | Reverse proxy directing external and internal subdomains to host ports and k3s ingress NodePorts. |
| **Cockpit** | Host Service | Server management, hardware metrics, and web terminal access. |
| **Portainer** | Docker Container | Graphical container management dashboard for the host's Docker engine. |
| **Beszel** | Docker Container | Lightweight server hardware agent monitoring CPU, RAM, and disk utilization. |
| **Openclaw** | Host Cron Job | Personal automation agent used for daily simple tasks. Integrates with Hindsight for memory updates/queries rather than writing directly to PostgreSQL. |

</div>

---

## ⚡ Smart Automation & Custom Integrations

To showcase practical DevOps, scripting, and SRE logic, the homelab runs several customized integrations:

### 1. Home Assistant Smart Battery Automations
*   **The Workflow:** To extend my laptop's physical battery lifespan, Home Assistant tracks the laptop's battery percentage over local API queries. When the battery level climbs to `80%`, Home Assistant triggers a smart plug to **cut off charging**. When it drops to `20%`, it toggles the smart plug to **begin charging** again.

### 2. Gotify SMS Forwarding Pipeline
*   **The Workflow:** To keep SMS messages unified on my active primary device, a custom script running on a secondary phone intercept calls/SMS notifications and invokes Gotify API endpoints. 

### 3. AI Agent Semantic Memory (Hindsight)
*   **The Workflow:** I run open-source AI agent workflows that require long-term context retention and memory recall. Hindsight provides semantic search and quick context injections for my AI agents. Hindsight connects directly to the PostgreSQL database with vector plugin to index and query context data dynamically.

---

<p align="center">
  <sub><b>omer-lab</b> • Declarative Home Server Infrastructure</sub>
  <br />
  <sub>Managed via GitOps with Flux CD &bull; Encrypted with SOPS/age &bull; Provisioned via Terraform</sub>
</p>