# Self-Healing Kubernetes Platform with GitOps and Chaos Engineering

<div align="center">

![Kubernetes](https://img.shields.io/badge/kubernetes-%23326ce5.svg?style=for-the-badge&logo=kubernetes&logoColor=white)
![Terraform](https://img.shields.io/badge/terraform-%235835CC.svg?style=for-the-badge&logo=terraform&logoColor=white)
![ArgoCD](https://img.shields.io/badge/ArgoCD-EF7B4D?style=for-the-badge&logo=argo&logoColor=white)
![Grafana](https://img.shields.io/badge/grafana-%23F46800.svg?style=for-the-badge&logo=grafana&logoColor=white)
![Prometheus](https://img.shields.io/badge/Prometheus-E6522C?style=for-the-badge&logo=Prometheus&logoColor=white)

**A production-ready, enterprise-grade self-healing Kubernetes platform with GitOps workflows and chaos engineering for reliability testing**

</div>

---

## 📋 Table of Contents

- [Overview](#overview)
- [Architecture](#architecture)
- [Features](#features)
- [Prerequisites](#prerequisites)
- [Quick Start](#quick-start)
- [Detailed Setup](#detailed-setup)
- [Project Structure](#project-structure)
- [Components](#components)
- [Usage](#usage)
- [Monitoring](#monitoring)
- [Chaos Engineering](#chaos-engineering)
- [Best Practices](#best-practices)
- [Troubleshooting](#troubleshooting)
- [Contributing](#contributing)
- [License](#license)

---

## 🎯 Overview

This project demonstrates a complete self-healing Kubernetes platform that combines:

- **Infrastructure as Code (IaC)**: Terraform for EKS cluster provisioning
- **GitOps**: ArgoCD for declarative continuous delivery
- **Chaos Engineering**: Chaos Mesh for proactive resilience testing
- **Observability**: Prometheus & Grafana for comprehensive monitoring
- **Self-Healing**: Aggressive health probes, HPA, and PDB for automatic recovery

### What is Self-Healing?

Self-healing systems automatically detect and recover from failures without human intervention. This platform implements self-healing through:

1. **Health Probes**: Aggressive liveness/readiness/startup probes
2. **Auto-Scaling**: HPA scales based on CPU/memory metrics
3. **Pod Distribution**: Anti-affinity and topology spread constraints
4. **Disruption Budgets**: Ensures minimum pod availability during updates
5. **Automatic Restarts**: Kubernetes automatically restarts failed containers
6. **GitOps Reconciliation**: ArgoCD continuously syncs desired state

---

## 🏗️ Architecture

```
┌─────────────────────────────────────────────────────────────────┐
│                         Developer Workflow                       │
│  Git Push → GitHub → ArgoCD (GitOps) → Kubernetes Cluster       │
└─────────────────────────────────────────────────────────────────┘
                                ↓
┌─────────────────────────────────────────────────────────────────┐
│                      EKS Cluster (AWS)                          │
│                                                                  │
│  ┌──────────────────────────────────────────────────────────┐  │
│  │  Namespace: applications                                  │  │
│  │  ┌────────────────────────────────────────────────────┐  │  │
│  │  │  Nginx App Deployment                              │  │  │
│  │  │  • 5 Replicas (Min: 3, Max: 10 - HPA)            │  │  │
│  │  │  • Aggressive Health Probes                       │  │  │
│  │  │  • Pod Anti-Affinity                              │  │  │
│  │  │  • PDB: MinAvailable = 2                          │  │  │
│  │  │  • Prometheus Metrics Exporter                    │  │  │
│  │  └────────────────────────────────────────────────────┘  │  │
│  └──────────────────────────────────────────────────────────┘  │
│                                ↕                                 │
│  ┌──────────────────────────────────────────────────────────┐  │
│  │  Namespace: chaos-mesh                                   │  │
│  │  • PodChaos: Kill 30% pods every 5 minutes              │  │  │
│  │  • NetworkChaos: Inject latency/packet loss            │  │  │
│  │  • StressChaos: CPU/Memory pressure                     │  │  │
│  │  • Chaos Dashboard UI                                    │  │  │
│  └──────────────────────────────────────────────────────────┘  │
│                                ↕                                 │
│  ┌──────────────────────────────────────────────────────────┐  │
│  │  Namespace: monitoring                                    │  │
│  │  • Prometheus: Metrics collection                        │  │  │
│  │  • Grafana: Visualization dashboards                     │  │  │
│  │  • ServiceMonitor: Auto-discovery                        │  │  │
│  │  • Alertmanager: Alert routing                           │  │  │
│  └──────────────────────────────────────────────────────────┘  │
│                                ↕                                 │
│  ┌──────────────────────────────────────────────────────────┐  │
│  │  Namespace: argocd                                        │  │
│  │  • ArgoCD Server                                          │  │  │
│  │  • Application Controller                                │  │  │
│  │  • Repo Server                                            │  │  │
│  │  • GitOps Automation                                      │  │  │
│  └──────────────────────────────────────────────────────────┘  │
└─────────────────────────────────────────────────────────────────┘
```

### Data Flow

1. **Development**: Developers push changes to GitHub
2. **GitOps**: ArgoCD detects changes and syncs to cluster
3. **Deployment**: Helm chart deploys Nginx application
4. **Chaos**: Chaos Mesh injects failures (pod kills, network issues)
5. **Self-Healing**: Kubernetes automatically recovers failed pods
6. **Monitoring**: Prometheus scrapes metrics, Grafana visualizes
7. **Observability**: Dashboard shows availability vs chaos events

---

## ✨ Features

### Infrastructure
- ✅ **EKS Cluster** with Terraform (Regional, HA across 3 AZs)
- ✅ **VPC with Public/Private Subnets** for secure networking
- ✅ **IRSA (IAM Roles for Service Accounts)** for secure AWS access
- ✅ **EKS Managed Add-ons** (VPC CNI, CoreDNS, kube-proxy, EBS CSI)
- ✅ **Cluster Encryption** with AWS KMS for secrets
- ✅ **NAT Gateways** for outbound internet access from private subnets
- ✅ **CloudWatch Logs** integration for cluster logging

### Application
- ✅ **Helm Chart** for Nginx with best practices
- ✅ **Aggressive Health Probes** (5s liveness, 3s readiness)
- ✅ **Horizontal Pod Autoscaler** (3-10 replicas)
- ✅ **Pod Disruption Budget** (min 2 available)
- ✅ **Anti-Affinity Rules** for HA distribution
- ✅ **Security Context** (non-root, read-only filesystem)
- ✅ **Prometheus Metrics** via nginx-exporter sidecar

### GitOps
- ✅ **ArgoCD** for continuous delivery
- ✅ **Automated Sync** with self-healing
- ✅ **Git as Source of Truth**
- ✅ **Multi-Environment Support**
- ✅ **RBAC & Access Control**

### Chaos Engineering
- ✅ **Pod Chaos**: Kill 30% of pods every 5 minutes
- ✅ **Network Chaos**: Latency, packet loss, partition
- ✅ **Stress Chaos**: CPU and memory pressure
- ✅ **Scheduled Experiments**: Automated chaos injection
- ✅ **Chaos Dashboard**: Visual experiment management

### Monitoring
- ✅ **Prometheus Stack** with 7-day retention
- ✅ **Grafana Dashboard** with custom visualizations
- ✅ **Pod Availability** tracking
- ✅ **Chaos Event Annotations** on graphs
- ✅ **Alert Rules** for proactive notifications
- ✅ **ServiceMonitor** for auto-discovery

---

## 📦 Prerequisites

### Required Tools
- **AWS CLI** v2 - [Install](https://docs.aws.amazon.com/cli/latest/userguide/getting-started-install.html)
- **Terraform** >= 1.5 - [Install](https://www.terraform.io/downloads)
- **kubectl** >= 1.28 - [Install](https://kubernetes.io/docs/tasks/tools/)
- **Helm** >= 3.12 - [Install](https://helm.sh/docs/intro/install/)
- **Git** - [Install](https://git-scm.com/downloads)

### Optional Tools
- **ArgoCD CLI** - [Install](https://argo-cd.readthedocs.io/en/stable/cli_installation/)
- **Chaos Mesh CLI** - [Install](https://chaos-mesh.org/docs/quick-start/#install-chaos-mesh-cli)

### AWS Requirements
- **AWS Account** with billing enabled
- **IAM Permissions**:
  - `AmazonEKSClusterPolicy`
  - `AmazonEKSServicePolicy`
  - `AmazonEKSWorkerNodePolicy`
  - `AmazonEC2FullAccess` (VPC and networking)
  - `IAMFullAccess` (for IRSA - IAM Roles for Service Accounts)

### Resources
- **Estimated Cost**: ~$150-200/month for dev environment
- **Minimum Node Pool**: 3 x t3.large instances (or t3.xlarge)
- **Storage**: ~100Gi for monitoring and logs

---

## 🚀 Quick Start

### 1. Clone Repository
```bash
git clone https://github.com/5zan-code/self-healing-k8s-platform.git
cd self-healing-k8s-platform/projects
```

### 2. Configure AWS
```bash
# Configure AWS credentials
aws configure

# Set your AWS account and region
export AWS_ACCOUNT_ID="your-aws-account-id"
export AWS_REGION="us-east-1"
```

### 3. Deploy Infrastructure
```bash
cd terraform

# Copy and edit variables
cp terraform.tfvars.example terraform.tfvars
# Edit terraform.tfvars with your AWS values

# Initialize Terraform
terraform init

# Review plan
terraform plan

# Deploy
terraform apply
```

### 4. Configure kubectl
```bash
# Get cluster credentials
aws eks update-kubeconfig \
  --region $AWS_REGION \
  --name self-healing-k8s-cluster

# Verify connection
kubectl get nodes
```

### 5. Install ArgoCD
```bash
cd ../argocd
chmod +x install-argocd.sh
./install-argocd.sh
```

### 6. Install Chaos Mesh
```bash
cd ../chaos-mesh
chmod +x install-chaos-mesh.sh
./install-chaos-mesh.sh
```

### 7. Install Monitoring
```bash
cd ../monitoring
chmod +x install-monitoring.sh
./install-monitoring.sh
```

### 8. Deploy Application via GitOps
```bash
# Update the repoURL in argocd/nginx-application.yaml
# Replace with your GitHub repository

cd ../argocd
kubectl apply -f app-project.yaml
kubectl apply -f nginx-application.yaml

# Check sync status
kubectl get application -n argocd
```

### 9. Start Chaos Experiments
```bash
cd ../chaos-mesh
kubectl apply -f podchaos.yaml
```

### 10. Access Dashboards

**ArgoCD**:
```bash
# Get credentials from installation output
# Or retrieve password:
kubectl -n argocd get secret argocd-initial-admin-secret \
  -o jsonpath="{.data.password}" | base64 -d
```

**Grafana**:
```bash
# Get credentials from installation output
# Access the dashboard at the LoadBalancer IP
```

**Chaos Mesh**:
```bash
# Access at the LoadBalancer IP shown in installation output
```

---

## 📖 Detailed Setup

### Step 1: Infrastructure Provisioning

The Terraform configuration creates:
- Regional EKS cluster with 3 zones
- VPC with public and private subnets across 3 availability zones
- NAT Gateways (one per AZ) for outbound connectivity
- Node pool with autoscaling (3-15 nodes)
- Required namespaces (applications, argocd, chaos-mesh, monitoring)

```bash
cd terraform

# Review variables
cat terraform.tfvars.example

# Customize as needed
vim terraform.tfvars

# Deploy
terraform init
terraform plan
terraform apply -auto-approve

# Save outputs
terraform output > ../outputs.txt
```

**Key Terraform Resources**:
- `aws_eks_cluster`: EKS cluster
- `aws_vpc`: VPC
- `aws_subnet`: Public and private subnets
- `aws_internet_gateway`: Internet Gateway
- `aws_nat_gateway`: NAT Gateways (3 for HA)
- `aws_eks_node_group`: Worker nodes

### Step 2: ArgoCD Installation

ArgoCD enables GitOps workflows:

```bash
cd argocd

# Install ArgoCD
./install-argocd.sh

# Wait for LoadBalancer IP (may take 2-3 minutes)
watch kubectl get svc argocd-server -n argocd

# Get admin password
export ARGOCD_PASSWORD=$(kubectl -n argocd get secret argocd-initial-admin-secret \
  -o jsonpath="{.data.password}" | base64 -d)

echo "ArgoCD Password: $ARGOCD_PASSWORD"

# Login via CLI (optional)
argocd login <ARGOCD_SERVER_IP> \
  --username admin \
  --password $ARGOCD_PASSWORD \
  --insecure

# Change password
argocd account update-password \
  --account admin \
  --current-password $ARGOCD_PASSWORD
```

### Step 3: Configure GitOps

1. **Fork/Clone Repository** to your GitHub account
2. **Update Application Manifest**:
   ```bash
   vim argocd/nginx-application.yaml
   # Change repoURL to your repository
   ```
3. **Deploy AppProject and Application**:
   ```bash
   kubectl apply -f argocd/app-project.yaml
   kubectl apply -f argocd/nginx-application.yaml
   ```
4. **Verify Sync**:
   ```bash
   kubectl get application -n argocd
   argocd app get nginx-app
   ```

### Step 4: Deploy Application

ArgoCD automatically syncs the Helm chart:

```bash
# Watch deployment
kubectl get pods -n applications -w

# Check status
kubectl get deployment,svc,hpa,pdb -n applications

# Test application
kubectl port-forward -n applications svc/nginx-app 8080:80
curl http://localhost:8080
```

### Step 5: Install Chaos Mesh

```bash
cd chaos-mesh

# Install via script
./install-chaos-mesh.sh

# Or manually
helm repo add chaos-mesh https://charts.chaos-mesh.org
helm install chaos-mesh chaos-mesh/chaos-mesh \
  --namespace=chaos-mesh \
  --set chaosDaemon.runtime=containerd \
  --set chaosDaemon.socketPath=/run/containerd/containerd.sock \
  --set dashboard.create=true

# Access dashboard
kubectl get svc -n chaos-mesh
```

### Step 6: Start Chaos Experiments

```bash
# Apply pod chaos (kills 30% of pods every 5 minutes)
kubectl apply -f chaos-mesh/podchaos.yaml

# Verify experiment
kubectl get podchaos -n chaos-mesh
kubectl describe podchaos nginx-pod-kill -n chaos-mesh

# Monitor pod kills in real-time
watch kubectl get pods -n applications

# Optional: Enable additional chaos
# Edit YAML files and remove 'enabled: "false"' label
kubectl apply -f chaos-mesh/networkchaos.yaml
kubectl apply -f chaos-mesh/stresschaos.yaml
```

### Step 7: Setup Monitoring

```bash
cd monitoring

# Install Prometheus + Grafana
./install-monitoring.sh

# Wait for LoadBalancer IPs
kubectl get svc -n monitoring

# Get Grafana credentials
export GRAFANA_PASSWORD=$(kubectl get secret -n monitoring prometheus-grafana \
  -o jsonpath="{.data.admin-password}" | base64 -d)

echo "Grafana Password: $GRAFANA_PASSWORD"

# Import dashboard
kubectl apply -f grafana-configmap.yaml

# Or import via UI (Dashboards → Import → Upload grafana-dashboard.json)
```

---

## 📁 Project Structure

```
projects/
├── README.md                          # This file
├── terraform/                         # Infrastructure as Code
│   ├── main.tf                        # Main Terraform configuration
│   ├── variables.tf                   # Input variables
│   ├── outputs.tf                     # Output values
│   ├── versions.tf                    # Provider versions
│   ├── terraform.tfvars.example       # Example variables file
│   └── modules/
│       └── eks/                       # EKS cluster module
│           ├── main.tf
│           ├── variables.tf
│           ├── outputs.tf
│           └── userdata.sh.tpl        # Node bootstrap script
├── helm/                              # Helm Charts
│   └── nginx-app/                     # Nginx application chart
│       ├── Chart.yaml                 # Chart metadata
│       ├── values.yaml                # Default values
│       └── templates/                 # Kubernetes manifests
│           ├── deployment.yaml        # Deployment with probes
│           ├── service.yaml           # ClusterIP service
│           ├── serviceaccount.yaml    # Service account
│           ├── configmap.yaml         # Nginx configuration
│           ├── hpa.yaml               # Horizontal Pod Autoscaler
│           ├── pdb.yaml               # Pod Disruption Budget
│           ├── ingress.yaml           # Ingress (optional)
│           ├── service-metrics.yaml   # Metrics service
│           └── _helpers.tpl           # Template helpers
├── argocd/                            # GitOps Configuration
│   ├── install-argocd.sh              # Installation script
│   ├── nginx-application.yaml         # Application manifest
│   └── app-project.yaml               # AppProject for RBAC
├── chaos-mesh/                        # Chaos Engineering
│   ├── install-chaos-mesh.sh          # Installation script
│   ├── podchaos.yaml                  # Pod kill experiments
│   ├── networkchaos.yaml              # Network chaos experiments
│   ├── stresschaos.yaml               # Resource stress experiments
│   └── workflow.yaml                  # Chaos workflow
└── monitoring/                        # Observability
    ├── install-monitoring.sh          # Installation script
    ├── grafana-dashboard.json         # Custom Grafana dashboard
    ├── grafana-configmap.yaml         # Dashboard ConfigMap
    └── README.md                      # Monitoring guide
```

---
## 🔧 Components

### 1. Terraform (Infrastructure)

**Purpose**: Provision and manage EKS cluster infrastructure

**Key Features**:
- Regional cluster with HA across 3 availability zones
- Private nodes with NAT Gateways for internet access
- IRSA (IAM Roles for Service Accounts) enabled
- Binary Authorization
- Shielded Nodes
- Managed Prometheus
- Network policy enabled
- Auto-scaling node pools

**Configuration**:
```hcl
# terraform.tfvars
project_id         = "your-project-id"
region             = "us-central1"
cluster_name       = "self-healing-k8s-cluster"
machine_type       = "e2-standard-4"
min_node_count     = 1
max_node_count     = 5
initial_node_count = 2
```

### 2. Helm Chart (Application)

**Purpose**: Package and deploy Nginx application

**Key Features**:
- **Aggressive Probes**:
  - Liveness: 5s period, 2 failures = restart
  - Readiness: 3s period, 2 failures = removed from service
  - Startup: 5s period, 6 failures allowed (30s total)
- **Auto-Scaling**: HPA with CPU (70%) and memory (80%) targets
- **High Availability**: 
  - Min 3 replicas, max 10
  - PDB ensures min 2 available
  - Anti-affinity spreads pods across nodes
- **Security**:
  - Non-root user (UID 101)
  - Read-only root filesystem
  - Dropped capabilities
- **Observability**:
  - Prometheus metrics via nginx-exporter
  - Custom health endpoints

**Health Endpoints**:
- `/health`: Liveness check
- `/ready`: Readiness check
- `/nginx_status`: Metrics for exporter

### 3. ArgoCD (GitOps)

**Purpose**: Continuous delivery and application lifecycle management

**Key Features**:
- **Automated Sync**: Detects Git changes and applies
- **Self-Healing**: Auto-corrects drift from desired state
- **Multi-Env**: Supports dev, staging, prod
- **RBAC**: Project-based access control
- **Sync Windows**: Control deployment times
- **Rollback**: Easy revert to previous versions

**Application Spec**:
```yaml
syncPolicy:
  automated:
    prune: true           # Delete resources not in Git
    selfHeal: true        # Fix manual changes
  syncOptions:
    - CreateNamespace=true
    - PrunePropagationPolicy=foreground
```

### 4. Chaos Mesh (Chaos Engineering)

**Purpose**: Inject controlled failures to test resilience

**Chaos Types**:

#### Pod Chaos
- **pod-kill**: Immediately terminates pods
- **pod-failure**: Makes pods unavailable temporarily
- **container-kill**: Kills specific containers

#### Network Chaos
- **delay**: Injects latency (e.g., 100ms + 50ms jitter)
- **loss**: Packet loss (e.g., 15%)
- **duplicate**: Duplicate packets
- **corrupt**: Corrupt packet data
- **partition**: Network partition/split-brain

#### Stress Chaos
- **cpu**: CPU pressure (workers × load%)
- **memory**: Memory pressure (size allocation)

**Schedule**:
```yaml
scheduler:
  cron: "*/5 * * * *"  # Every 5 minutes
```

**Example Experiment**:
```yaml
apiVersion: chaos-mesh.org/v1alpha1
kind: PodChaos
metadata:
  name: nginx-pod-kill
spec:
  action: pod-kill
  mode: fixed-percent
  value: "30"               # Kill 30% of pods
  selector:
    namespaces:
      - applications
    labelSelectors:
      "app.kubernetes.io/name": "nginx-app"
  scheduler:
    cron: "*/5 * * * *"     # Every 5 minutes
```

### 5. Monitoring (Prometheus + Grafana)

**Purpose**: Observe system behavior and correlate with chaos events

**Components**:

#### Prometheus
- Scrapes metrics every 15s
- 7-day retention
- 50Gi storage
- Auto-discovers targets via ServiceMonitor

#### Grafana
- Pre-configured dashboards
- Chaos event annotations
- Custom queries for availability
- Alert visualization

**Key Metrics**:
```promql
# Pod Availability
(sum(kube_pod_status_phase{phase="Running"}) / sum(kube_pod_status_phase)) * 100

# Restart Rate
sum(rate(kube_pod_container_status_restarts_total[5m])) * 300

# Request Rate
sum(rate(nginx_http_requests_total[2m]))

# Response Time (p95)
histogram_quantile(0.95, rate(nginx_http_request_duration_seconds_bucket[5m]))
```

---

## 💻 Usage

### Accessing Services

#### ArgoCD
```bash
# Get IP
kubectl get svc argocd-server -n argocd

# Or port-forward
kubectl port-forward -n argocd svc/argocd-server 8080:443

# Access: https://localhost:8080
# Username: admin
# Password: (from installation or secret)
```

#### Chaos Mesh Dashboard
```bash
# Get IP
kubectl get svc chaos-dashboard -n chaos-mesh

# Or port-forward
kubectl port-forward -n chaos-mesh svc/chaos-dashboard 2333:2333

# Access: http://localhost:2333
```

#### Grafana
```bash
# Get IP
kubectl get svc prometheus-grafana -n monitoring

# Or port-forward
kubectl port-forward -n monitoring svc/prometheus-grafana 3000:80

# Access: http://localhost:3000
# Username: admin
# Password: (from installation or secret)
```

#### Nginx Application
```bash
# Port-forward
kubectl port-forward -n applications svc/nginx-app 8080:80

# Test
curl http://localhost:8080
curl http://localhost:8080/health
curl http://localhost:8080/ready
```

### Common Operations

#### View Application Status
```bash
# ArgoCD applications
kubectl get application -n argocd
argocd app list
argocd app get nginx-app

# Kubernetes resources
kubectl get all -n applications
kubectl describe deployment nginx-app -n applications
kubectl get hpa -n applications
kubectl get pdb -n applications
```

#### Trigger Manual Sync
```bash
argocd app sync nginx-app
# Or via kubectl
kubectl patch application nginx-app -n argocd \
  --type merge -p '{"operation":{"sync":{}}}'
```

#### View Chaos Experiments
```bash
# List all experiments
kubectl get podchaos,networkchaos,stresschaos -n chaos-mesh

# Describe specific experiment
kubectl describe podchaos nginx-pod-kill -n chaos-mesh

# View experiment events
kubectl get events -n chaos-mesh --sort-by='.lastTimestamp'
```

#### Scale Application
```bash
# Manual scaling (will be overridden by HPA)
kubectl scale deployment nginx-app -n applications --replicas=8

# Adjust HPA
kubectl edit hpa nginx-app -n applications
```

#### View Logs
```bash
# Application logs
kubectl logs -n applications deployment/nginx-app -f

# Specific pod
kubectl logs -n applications pod/nginx-app-xxx -c nginx

# ArgoCD logs
kubectl logs -n argocd deployment/argocd-server -f

# Chaos Mesh logs
kubectl logs -n chaos-mesh deployment/chaos-controller-manager -f
```

#### Pause/Resume Chaos
```bash
# Pause experiment
kubectl annotate podchaos nginx-pod-kill -n chaos-mesh \
  experiment.chaos-mesh.org/pause=true

# Resume experiment
kubectl annotate podchaos nginx-pod-kill -n chaos-mesh \
  experiment.chaos-mesh.org/pause-

# Delete experiment
kubectl delete podchaos nginx-pod-kill -n chaos-mesh
```

---

## 📊 Monitoring

### Grafana Dashboard

The custom dashboard includes:

1. **Pod Availability vs Chaos Events**
   - Time series showing running/ready pods percentage
   - Red annotations mark chaos events
   - Visualizes self-healing in action

2. **Running Pods Gauge**
   - Current count of running pods
   - Color-coded thresholds

3. **Unhealthy Pods**
   - Count of pods not in Running state
   - Alerts when > 0

4. **Pod Restart Rate**
   - Bar chart of restarts over time
   - Shows recovery patterns

5. **Nginx Request Rate**
   - Requests per second
   - Shows impact of pod kills

6. **Response Time Percentiles**
   - p50, p95, p99 latencies
   - Tracks performance degradation

7. **CPU Usage by Pod**
   - Individual pod CPU consumption
   - Identifies resource issues

8. **Memory Usage by Pod**
   - Individual pod memory consumption
   - Detects memory leaks

### Query Examples

**Availability During Chaos**:
```promql
avg_over_time(
  (sum(kube_pod_status_phase{namespace="applications", pod=~"nginx-app.*", phase="Running"}) 
  / sum(kube_pod_status_phase{namespace="applications", pod=~"nginx-app.*"})) * 100
  [5m]
)
```

**Recovery Time**:
```promql
time() - 
  max(timestamp(
    (sum(kube_pod_status_phase{namespace="applications", pod=~"nginx-app.*", phase="Running"}) 
    / sum(kube_pod_status_phase{namespace="applications", pod=~"nginx-app.*"})) < 1
  ))
```

**Self-Healing Effectiveness**:
```promql
avg_over_time(
  (sum(kube_pod_status_phase{namespace="applications", pod=~"nginx-app.*", phase="Running"}) 
  >= bool 3) [1h]
) * 100
```

### Alerting

Create alerts for critical conditions:

```yaml
groups:
- name: nginx-app
  rules:
  - alert: LowPodAvailability
    expr: |
      (sum(kube_pod_status_phase{namespace="applications", pod=~"nginx-app.*", phase="Running"}) 
      / sum(kube_pod_status_phase{namespace="applications", pod=~"nginx-app.*"})) * 100 < 60
    for: 2m
    labels:
      severity: warning
    annotations:
      summary: "Low pod availability"
      description: "Only {{ $value }}% of pods are running"
```

---

## 🔬 Chaos Engineering

### Philosophy

Chaos engineering is the discipline of experimenting on a system to build confidence in its capability to withstand turbulent conditions.

### Chaos Experiments

#### 1. Pod Kill (Active by Default)
**File**: `chaos-mesh/podchaos.yaml`

Kills 30% of nginx pods every 5 minutes to test:
- Pod restart speed
- Service continuity
- HPA response
- PDB effectiveness

**Expected Behavior**:
- Pods restart within 10-30 seconds
- Service remains available (PDB ensures 2 pods minimum)
- HPA scales up if needed
- No user-facing downtime

#### 2. Network Delay (Disabled by Default)
**File**: `chaos-mesh/networkchaos.yaml`

Injects 100ms latency + 50ms jitter to test:
- Application timeout handling
- Client retry logic
- User experience degradation

**Enable**:
```bash
# Remove 'enabled: "false"' label
kubectl apply -f chaos-mesh/networkchaos.yaml
```

#### 3. CPU/Memory Stress (Disabled by Default)
**File**: `chaos-mesh/stresschaos.yaml`

Applies CPU/memory pressure to test:
- Resource limit enforcement
- HPA scaling triggers
- OOM kill recovery

**Enable**:
```bash
kubectl apply -f chaos-mesh/stresschaos.yaml
```

#### 4. Chaos Workflow
**File**: `chaos-mesh/workflow.yaml`

Sequential chaos experiment:
1. Kill 30% of pods
2. Wait 2 minutes for recovery
3. Inject network delay
4. Wait 2 minutes
5. Apply CPU stress

**Run**:
```bash
kubectl apply -f chaos-mesh/workflow.yaml
```

### Best Practices

1. **Start Small**: Begin with pod kills, then add complexity
2. **Monitor Continuously**: Watch Grafana during experiments
3. **Document Results**: Record recovery times and issues
4. **Gradually Increase**: Slowly increase chaos intensity
5. **Business Hours**: Run experiments during low-traffic periods
6. **Blast Radius**: Limit chaos to specific namespaces/labels
7. **Rollback Plan**: Know how to quickly stop experiments

### Safety

- **PDB Protection**: Ensures minimum pods always available
- **Namespace Isolation**: Chaos limited to `applications` namespace
- **Percentage-Based**: Affects only a portion of pods
- **Scheduled**: Predictable experiment times
- **Dashboard Control**: Easy pause/resume via UI

---

## 🎯 Best Practices

### Infrastructure

1. **Regional Clusters**: Deploy EKS across multiple availability zones for HA
2. **Private Nodes**: Keep nodes on private subnets
3. **IRSA**: Use IAM Roles for Service Accounts for secure AWS service access
4. **Resource Limits**: Set appropriate limits and requests
5. **Node Groups**: Use multiple node groups for different workloads
6. **Managed Add-ons**: Use EKS managed add-ons for VPC CNI, CoreDNS, kube-proxy
7. **Encryption**: Enable encryption at rest with KMS and in transit with TLS

### Application

1. **Health Probes**: Always define liveness/readiness/startup
2. **Resource Limits**: Set limits and requests
3. **HPA**: Enable auto-scaling for variable load
4. **PDB**: Prevent too many simultaneous disruptions
5. **Anti-Affinity**: Spread pods across nodes/zones
6. **Security Context**: Run as non-root, read-only filesystem
7. **Graceful Shutdown**: Handle SIGTERM properly

### GitOps

1. **Single Source of Truth**: All config in Git
2. **Branch Strategy**: Use branches for environments
3. **Automated Sync**: Enable auto-sync with self-heal
4. **Sync Windows**: Control deployment times
5. **RBAC**: Implement least-privilege access
6. **Secret Management**: Use Sealed Secrets or external secrets
7. **Review Process**: Require PRs for production changes

### Chaos Engineering

1. **Hypothesis-Driven**: Define expected outcomes
2. **Gradual Rollout**: Start small, increase slowly
3. **Monitor Everything**: Watch metrics during experiments
4. **Document Findings**: Record what works and what fails
5. **Fix Issues**: Address weaknesses discovered
6. **Regular Cadence**: Schedule experiments consistently
7. **GameDays**: Run comprehensive scenarios periodically

### Monitoring

1. **SLIs/SLOs**: Define service level indicators/objectives
2. **Alerting**: Alert on symptoms, not causes
3. **Dashboards**: Create role-specific dashboards
4. **Log Aggregation**: Centralize logs for analysis
5. **Distributed Tracing**: Implement for complex flows
6. **Retention**: Balance cost vs historical data needs
7. **Runbooks**: Document response procedures

---

## 🐛 Troubleshooting

### Infrastructure Issues

#### Terraform Apply Fails
```bash
# Verify AWS CLI configuration
aws configure list

# Check IAM permissions
aws iam get-user
aws sts get-caller-identity

# Check EKS service availability
aws eks list-clusters --region $AWS_REGION

# Re-run with debug
TF_LOG=DEBUG terraform apply
```

#### Can't Connect to Cluster
```bash
# Re-fetch credentials
aws eks update-kubeconfig \
  --region $AWS_REGION \
  --name self-healing-k8s-cluster

# Verify kubeconfig
kubectl config view
kubectl config current-context

# Test connection
kubectl cluster-info
kubectl get nodes
```

### Application Issues

#### Pods CrashLooping
```bash
# Check pod status
kubectl describe pod <pod-name> -n applications

# View logs
kubectl logs <pod-name> -n applications --previous

# Check events
kubectl get events -n applications --sort-by='.lastTimestamp'

# Common causes:
# - Image pull errors
# - Failed health probes
# - Resource limits too low
# - Configuration errors
```

#### HPA Not Scaling
```bash
# Check HPA status
kubectl get hpa -n applications
kubectl describe hpa nginx-app -n applications

# Verify metrics server
kubectl top nodes
kubectl top pods -n applications

# Check resource requests are set
kubectl get deployment nginx-app -n applications -o yaml | grep -A 5 resources
```

#### Service Unreachable
```bash
# Check service
kubectl get svc -n applications
kubectl describe svc nginx-app -n applications

# Verify endpoints
kubectl get endpoints nginx-app -n applications

# Test from within cluster
kubectl run test-pod --rm -i --tty --image=busybox -- sh
wget -O- http://nginx-app.applications.svc.cluster.local
```

### ArgoCD Issues

#### Application Out of Sync
```bash
# Check application status
argocd app get nginx-app

# View diff
argocd app diff nginx-app

# Force sync
argocd app sync nginx-app --force

# Check for ignored differences
kubectl get application nginx-app -n argocd -o yaml | grep -A 10 ignoreDifferences
```

#### Can't Access UI
```bash
# Check server status
kubectl get pods -n argocd
kubectl logs -n argocd deployment/argocd-server

# Verify service
kubectl get svc argocd-server -n argocd

# Reset password
argocd account update-password
```

### Chaos Mesh Issues

#### Experiments Not Running
```bash
# Check controller logs
kubectl logs -n chaos-mesh deployment/chaos-controller-manager

# Verify RBAC
kubectl get clusterrole,clusterrolebinding -l app.kubernetes.io/component=controller-manager

# Check experiment status
kubectl describe podchaos nginx-pod-kill -n chaos-mesh

# Common causes:
# - Label selectors don't match
# - Namespace incorrect
# - Chaos Mesh not fully installed
```

#### Too Much Chaos
```bash
# Pause all experiments
kubectl get podchaos,networkchaos,stresschaos -n chaos-mesh -o name | \
  xargs -I {} kubectl annotate {} experiment.chaos-mesh.org/pause=true

# Or delete
kubectl delete podchaos,networkchaos,stresschaos --all -n chaos-mesh
```

### Monitoring Issues

#### No Metrics in Grafana
```bash
# Check Prometheus targets
kubectl port-forward -n monitoring svc/prometheus-kube-prometheus-prometheus 9090:9090
# Visit http://localhost:9090/targets

# Verify ServiceMonitor
kubectl get servicemonitor -n monitoring
kubectl describe servicemonitor nginx-app-metrics -n monitoring

# Check metrics endpoint
kubectl port-forward -n applications svc/nginx-app-metrics 9113:9113
curl http://localhost:9113/metrics
```

#### Grafana Can't Connect to Prometheus
```bash
# Check Grafana logs
kubectl logs -n monitoring deployment/prometheus-grafana

# Verify datasource
kubectl exec -n monitoring deployment/prometheus-grafana -- \
  curl -s http://prometheus-kube-prometheus-prometheus:9090/api/v1/query?query=up

# Test connection from Grafana pod
kubectl exec -n monitoring deployment/prometheus-grafana -it -- sh
wget -O- http://prometheus-kube-prometheus-prometheus:9090/-/healthy
```

---

## 🤝 Contributing

Contributions are welcome! Please follow these guidelines:

1. **Fork** the repository
2. **Create** a feature branch (`git checkout -b feature/amazing-feature`)
3. **Commit** your changes (`git commit -m 'Add amazing feature'`)
4. **Push** to the branch (`git push origin feature/amazing-feature`)
5. **Open** a Pull Request

### Development Setup
```bash
# Clone your fork
git clone https://github.com/your-username/self-healing-k8s-platform.git
cd self-healing-k8s-platform

# Create branch
git checkout -b feature/my-feature

# Make changes and test

# Commit
git add .
git commit -m "Description of changes"

# Push
git push origin feature/my-feature
```

### Code Standards
- Use consistent formatting (Terraform fmt, YAML lint)
- Document all resources
- Include examples
- Test changes before submitting

---

## 📄 License
This project is licensed under the MIT License - see the LICENSE file for details.

---

## 🙏 Acknowledgments

- **Kubernetes Community**: For the amazing platform
- **ArgoCD Team**: For GitOps excellence
- **Chaos Mesh Team**: For chaos engineering tools
- **Prometheus & Grafana**: For observability
- **Amazon Web Services**: For EKS platform

---

## 📚 Additional Resources

### Documentation
- [Kubernetes Docs](https://kubernetes.io/docs/)
- [Amazon EKS Docs](https://docs.aws.amazon.com/eks/)
- [Terraform AWS Provider](https://registry.terraform.io/providers/hashicorp/aws/latest/docs)
- [ArgoCD Docs](https://argo-cd.readthedocs.io/)
- [Chaos Mesh Docs](https://chaos-mesh.org/docs/)
- [Prometheus Docs](https://prometheus.io/docs/)
- [Grafana Docs](https://grafana.com/docs/)

### Books
- **Site Reliability Engineering** by Google
- **The Phoenix Project** by Gene Kim
- **Kubernetes Patterns** by Bilgin Ibryam
- **Chaos Engineering** by Casey Rosenthal

### Articles
- [Principles of Chaos Engineering](https://principlesofchaos.org/)
- [GitOps](https://www.gitops.tech/)
- [The Twelve-Factor App](https://12factor.net/)
- [SRE Best Practices](https://sre.google/)


---

## 🗺️ Roadmap

- [ ] Multi-cluster support with ArgoCD ApplicationSets
- [ ] Advanced chaos scenarios (zone failures, network partitions)
- [ ] Cost optimization with EKS Fargate for serverless pods
- [ ] Service mesh integration (Istio/Linkerd)
- [ ] Security scanning with Trivy/Falco
- [ ] CI/CD pipeline examples
- [ ] Multi-environment (dev/staging/prod) setup
- [ ] Disaster recovery procedures
- [ ] Performance benchmarking suite

---

<div align="center">

**Built with ❤️ by DevOps Engineer for DevOps Engineers**

[⬆ Back to Top](#self-healing-kubernetes-platform-with-gitops-and-chaos-engineering)

</div>
