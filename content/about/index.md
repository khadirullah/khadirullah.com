---
title: "About"
description: "I started out fixing PCs and routers. Now I'm a DevOps engineer who builds CI/CD pipelines and AWS infrastructure with Docker, Kubernetes and Terraform."
showDate: false
showReadingTime: false
showAuthor: false
showPagination: false
showTableOfContents: true
---

## Hey, I'm Khadirullah 👋

{{< lead >}}
DevOps & Cloud Engineer with 4+ years of professional IT experience and a B.Tech in Computer Science.
I build CI/CD pipelines, manage cloud infrastructure on AWS, and automate deployments using Docker, Kubernetes, and Terraform. Recently built uptime-checker, a six-service app with a GitHub Actions DevSecOps pipeline, Trivy gates and ArgoCD deploys, an EKS cluster on AWS with Prometheus, Grafana and Alertmanager, and a 3-node Kubernetes cluster that comes up from a single `terraform apply`.
{{< /lead >}}

---

## My Journey

{{< timeline >}}

{{< timelineItem icon="code" header="Hands-On IT Work" badge="Where It Started" >}}
Assembling PCs, installing operating systems, configuring routers, optimizing WiFi networks, and setting up CCTV systems. I was the go-to person for anything hardware or networking related.
{{< /timelineItem >}}

{{< timelineItem icon="graduation-cap" header="B.Tech in Computer Science" badge="2022" >}}
Graduated from Andhra University. Explored full-stack development but realized I enjoyed the infrastructure side more than building web applications.
{{< /timelineItem >}}

{{< timelineItem icon="shield" header="Engineer (Programmer, Network & System Admin)" badge="Jul 2019 – Nov 2023 · 4y 5m" >}}
Sole engineer running end-to-end IT operations for the organization. Workstation provisioning, network administration, a company-wide Windows to Linux migration, OpenWRT router firmware, hardware maintenance, and CCTV.
{{< /timelineItem >}}

{{< timelineItem icon="cloud" header="DevOps & Cloud Engineering" badge="Dec 2023 – Present" >}}
Building CI/CD pipelines with Jenkins and GitHub Actions, provisioning Kubernetes clusters with Terraform and kubeadm, and writing infrastructure as code for AWS.
{{< /timelineItem >}}

{{< /timeline >}}

---

## Skills

<span class="text-2xl">{{< icon "cloud" >}}</span> **Cloud & Infrastructure**
- AWS: EC2, VPC, subnets, security groups, ELB, EKS, S3, IAM, Route 53, CloudWatch
- Terraform: modular infrastructure as code, variables, outputs, state
- Ansible: configuration management and playbooks

<span class="text-2xl">{{< icon "docker" >}}</span> **Containers & Orchestration**
- Docker: Dockerfiles, custom images, multi-stage builds, Docker Compose
- Kubernetes: Deployments, Services, RBAC, NetworkPolicies, Ingress, SecurityContexts, HPA
- GitOps: ArgoCD with sync waves, Kustomize overlays, Sealed Secrets
- Cluster provisioning: kubeadm, kops

<span class="text-2xl">{{< icon "git" >}}</span> **CI/CD & Tooling**
- Jenkins: pipelines with SonarQube, Trivy, Docker, and Kubernetes integration
- GitHub Actions: automated testing, publishing, and deployment
- Git, Maven, Gradle, npm, Bash scripting

<span class="text-2xl">{{< icon "linux" >}}</span> **Systems & Networking**
- Linux: administration, systemd, networking, troubleshooting
- Virtualisation: QEMU/KVM and libvirt
- DNS: SPF, DKIM, DMARC configuration
- Networking: router configuration, OpenWRT, WiFi optimization, TCP/IP, iptables

🐍 **Scripting & Automation**
- Python: API integration, automation scripts, Flask
- SQL: cross-source queries with Coral for incident correlation
- Bash: system administration and deployment automation

🔒 **Monitoring & Security**
- Prometheus, Grafana, Alertmanager: PromQL alert rules, kube-state-metrics, node-exporter
- Sentry: error tracking and incident monitoring
- Slack: incident alerting and team notifications
- Coral SQL: cross-source API queries (GitHub + Sentry + Slack)
- Fernet AES encryption, SSL/TLS, IAM, Cloudflare

---

## Projects

### Uptime Checker, a DevSecOps pipeline with a real application behind it

A website monitor built so that a pipeline would have something real to build, scan and deploy. Six services in two languages: a FastAPI api, a Go worker, an nginx board, a one-shot migration job, Postgres 18 and Redis 8. On every merge to main, GitHub Actions builds only the services that changed, runs `pytest`, `go test -race` and `hadolint`, scans each image with Trivy and fails on any fixable HIGH or CRITICAL, pushes to GHCR tagged with the commit sha, and opens a pull request that pins that sha in the release overlay. ArgoCD deploys the merged overlay in sync waves, with the migration job as a hook.

In the cluster, a Sealed Secret holds the database password, default-deny NetworkPolicies allow one rule per arrow in the diagram, and an HPA scales the api. The write-up covers the four things that broke on the way to a green deploy.

**Tech:** Python, FastAPI, Go, nginx, Postgres, Redis, Docker, GitHub Actions, Trivy, hadolint, Kustomize, ArgoCD, Sealed Secrets, Kubernetes

{{< github repo="khadirullah/uptime-checker" >}}

[Read the full write-up](/blog/uptime-checker-devsecops-pipeline/)

---

### Terraform EKS Monitoring Stack

An EKS cluster on AWS built with Terraform, with Prometheus, Grafana and Alertmanager running on it. Terraform creates a VPC across two availability zones with private subnets and a NAT gateway, the EKS control plane and a managed node group. kube-state-metrics and node-exporter feed five alert rules.

I applied it to live AWS three times and broke it on purpose. A crashing pod fired `PodCrashLooping`, and a node with its kubelet stopped fired `NodeNotReady`. The runs found three bugs that `terraform validate` never caught. A crash alert went quiet while the pod was still crashing, Grafana ran out of memory at 512Mi, and a missing upgrade policy could have raised the control plane bill from $0.10 to $0.60 an hour.

**Tech:** Terraform, AWS, EKS, VPC, IAM, Prometheus, Grafana, Alertmanager, Kubernetes

{{< github repo="khadirullah/terraform-eks-monitoring" >}}

[Read the full write-up](/blog/terraform-eks-monitoring-live-run/)

---

### ☸️ Local Kubernetes Cluster with Terraform

A 3-node kubeadm cluster on QEMU/KVM that comes up from a single `terraform apply`. The Terraform libvirt provider creates the VMs, cloud-init installs containerd and kubeadm, Calico runs as the CNI through the Tigera operator, and workers fetch the join token over HTTP, so the build never needs SSH. Roughly 7 minutes from nothing to a ready cluster.

Minikube and Kind hide the parts worth learning. This gives real multi-node topology, real VM networking, and actual kubeadm experience, which is the same provisioning workflow used in production.

**Tech:** Terraform, Libvirt, QEMU/KVM, Kubernetes, kubeadm, Calico, Cloud-Init, Bash

{{< github repo="khadirullah/local-k8s-terraform" >}}

[Read the full write-up](/blog/local-k8s-terraform-cluster/)

---

### 🔍 DevOps Incident Investigator
*Hackathon: Pirates of the Coral-bean (WeMakeDevs, May 2026), Top 50 showcase project*

An AI-powered incident correlation tool that JOINs data from GitHub PRs, Sentry errors, and Slack messages using cross-source SQL via Coral, so the whole picture sits in one view instead of five browser tabs. Features a web dashboard with real-time incident timeline, Gemini AI root-cause analysis, one-click Slack alerting, natural-language-to-SQL queries, and encrypted token management.

**Tech:** Python, Flask, Coral SQL, Gemini 2.0 Flash, Docker, GitHub Actions, Slack API, Sentry API

{{< github repo="khadirullah/devops-incident-investigator" >}}

[Read the full write-up](/blog/devops-incident-investigator/)

---

### CI/CD Pipelines

Built end-to-end Jenkins pipelines:

`code commit` → `static analysis (SonarQube)` → `Docker build` → `vulnerability scanning (Trivy)` → `push to registry` → `deploy on Kubernetes with AWS ELB`

### Kubernetes Workloads

Deployments, ReplicaSets, Services (ClusterIP, NodePort, LoadBalancer), NGINX Ingress, ingress and egress NetworkPolicies, certificate-based users with verb-level RBAC, and capability control through SecurityContext.

### Infrastructure as Code

Provisioned AWS infrastructure using Terraform: VPCs with public and private subnets, EC2 instances, security groups, IAM roles, S3 buckets, load balancers, and Route 53 records.

---

### DiagView

A lightweight interactive SVG/Mermaid diagram viewer with search, export, and deep linking. Published to npm at v1.2.0 with 1228 unit tests, 1008 browser tests and fully automated CI/CD.

{{< github repo="khadirullah/diagview" >}}

[Live demo](https://diagview.khadirullah.com/) · [Read the full write-up](/blog/introducing-diagview/)

### This Website

Hugo + Blowfish theme, deployed on Cloudflare Pages with custom domain, DNS records, and email authentication (SPF/DKIM/DMARC). → [khadirullah.com](https://khadirullah.com)

{{< github repo="khadirullah/khadirullah.com" >}}

---

## Get In Touch

{{< alert "email" >}}
I'm actively looking for **DevOps Engineer**, **Cloud Engineer**, and **Linux System Administrator** roles in **Hyderabad**, **Bangalore**, or **remote**. Immediate joiner.
{{< /alert >}}

- {{< icon "email" >}} **Email:** [contact@khadirullah.com](mailto:contact@khadirullah.com)
- {{< icon "github" >}} **GitHub:** [github.com/khadirullah](https://github.com/khadirullah)
- {{< icon "linkedin" >}} **LinkedIn:** [linkedin.com/in/khadirullah](https://linkedin.com/in/khadirullah)
- {{< icon "x-twitter" >}} **X (Twitter):** [x.com/khadirullah_](https://x.com/khadirullah_)
- 📄 **Resume:** [View Resume](/resume/)

{{< button href="mailto:contact@khadirullah.com" >}}
{{< icon "email" >}} &nbsp; Contact Me
{{< /button >}}
