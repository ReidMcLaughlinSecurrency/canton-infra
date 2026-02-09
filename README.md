# Canton Tokenization Service Infrastructure

Infrastructure as Code (IaC) repository for deploying the Canton Tokenization Service on Azure Kubernetes Service (AKS).

## Repository Structure

### `ctsapp2-azure-infra/`
Terraform modules for provisioning Azure infrastructure including:
- **AKS clusters** with Application Gateway Ingress Controller (AGIC)
- **Networking**: VNets, subnets, peering, DNS (public/private)
- **Storage**: Azure Storage Accounts and containers
- **Database**: PostgreSQL Flexible Server
- **Security**: Azure Key Vault, Web Application Firewall (WAF)
- **Monitoring**: Log Analytics workspace

**Key Files:**
- `main.tf` - Root module orchestrating all infrastructure components
- `variables.tf` - Input variables for customization
- `modules/` - Reusable Terraform modules (aks, agic, dns, kv, pg, rg, sa, vnet, waf)
- `environments/` - Environment-specific configurations
- `azure-pipelines.yml` - CI/CD pipeline for infrastructure deployment

### `addons/`
Kubernetes cluster add-ons deployed via Helm:
- **cert-manager** - TLS certificate management with Let's Encrypt
- **external-dns** - Automatic DNS record management for Azure DNS
- **external-secrets** - Sync secrets from Azure Key Vault to Kubernetes

**Deployment:** `addons-deploy-pipeline.yml` and `addons-deploy-pipeline-cts2.yml`

### `canton-tokenization-services/` & `canton-tokenization-services2/`
Application deployment configurations:
- Helm values for Canton Tokenization Service
- Kubernetes manifests (namespaces, ingress, external secrets)
- Azure DevOps pipelines for application deployment

**Deployment:** `cts-deploy-pipeline.yml`

### `azure-pipelines/templates/`
Reusable Azure DevOps pipeline templates:
- Docker build
- GitHub Container Registry authentication
- Nix setup
- UI code generation and installation

## Deployment Flow

1. **Infrastructure** - Terraform provisions Azure resources (AKS, networking, databases, etc.)
2. **Add-ons** - Helm charts deploy cluster-level services (cert-manager, external-dns, external-secrets)
3. **Application** - Canton Tokenization Service deployed via Helm from GHCR

## Key Technologies

- **IaC**: Terraform
- **Container Orchestration**: Azure Kubernetes Service (AKS)
- **CI/CD**: Azure DevOps Pipelines
- **Package Management**: Helm
- **Cloud Provider**: Microsoft Azure
- **Ingress**: Application Gateway Ingress Controller (AGIC)

## Supported Environments

dev, qa, uat, stg, prd, int, tst, pre, lab, drp, hot, sim, ops, loc, wrk, dbg, clt, ext, dem, rev, poc
