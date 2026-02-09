# Canton Tokenization Service - Architecture Diagram

```mermaid
graph TB
    subgraph "Azure Subscription"
        subgraph "Resource Group"
            subgraph "Networking"
                VNET[Virtual Network]
                SUBNET_AKS[AKS Subnet]
                SUBNET_AGIC[AGIC Subnet]
                SUBNET_DB[Database Subnet]
                DNS_PUB[Public DNS Zone]
                DNS_PRIV[Private DNS Zone]
            end

            subgraph "Security"
                KV[Key Vault]
                WAF[Web Application Firewall]
            end

            subgraph "Ingress"
                AGIC[Application Gateway<br/>Ingress Controller]
            end

            subgraph "AKS Cluster"
                subgraph "System Addons"
                    CERT[cert-manager]
                    EXTDNS[external-dns]
                    EXTSEC[external-secrets]
                end
                
                subgraph "Application"
                    CTS[Canton Tokenization<br/>Service]
                end
            end

            subgraph "Data Layer"
                PG[(PostgreSQL<br/>Flexible Server)]
                SA[Storage Account]
            end

            subgraph "Monitoring"
                LA[Log Analytics<br/>Workspace]
            end
        end

        subgraph "Hub Networks"
            HUB_TEL[Telemetry Hub VNet]
            HUB_DEP[Deployer Hub VNet]
        end
    end

    subgraph "External"
        GHCR[GitHub Container<br/>Registry]
        LETSENCRYPT[Let's Encrypt]
        INTERNET[Internet]
    end

    %% Networking connections
    VNET --> SUBNET_AKS
    VNET --> SUBNET_AGIC
    VNET --> SUBNET_DB
    VNET -.peer.-> HUB_TEL
    VNET -.peer.-> HUB_DEP

    %% Ingress flow
    INTERNET --> WAF
    WAF --> AGIC
    AGIC --> CTS

    %% Application dependencies
    CTS --> PG
    CTS --> SA
    CTS --> KV
    
    %% Addon integrations
    CERT -.TLS certs.-> CTS
    EXTDNS -.DNS records.-> DNS_PUB
    EXTSEC -.secrets.-> KV
    CERT -.challenge.-> LETSENCRYPT

    %% External dependencies
    CTS -.pull image.-> GHCR

    %% Monitoring
    CTS -.logs/metrics.-> LA
    AGIC -.logs/metrics.-> LA

    %% DNS
    DNS_PRIV -.private DNS.-> PG
    DNS_PUB -.public DNS.-> AGIC

    style CTS fill:#0078d4
    style AGIC fill:#50e6ff
    style KV fill:#ffb900
    style PG fill:#00a4ef
    style AKS fill:#e8f4f8
```

## Component Overview

### Networking Layer
- **Virtual Network**: Isolated network with multiple subnets
- **Subnets**: Separate subnets for AKS, Application Gateway, and Database
- **VNet Peering**: Connections to Telemetry and Deployer hub networks
- **DNS**: Public DNS for external access, Private DNS for internal services

### Security Layer
- **Key Vault**: Centralized secrets management
- **WAF**: Web Application Firewall for threat protection
- **External Secrets**: Syncs secrets from Key Vault to Kubernetes

### Ingress Layer
- **Application Gateway**: Layer 7 load balancer with AGIC
- **cert-manager**: Automated TLS certificate management
- **external-dns**: Automatic DNS record creation

### Compute Layer
- **AKS Cluster**: Managed Kubernetes service
- **System Node Pool**: Infrastructure workloads
- **User Node Pools**: Application workloads

### Data Layer
- **PostgreSQL Flexible Server**: Managed database service
- **Storage Account**: Blob storage for application data

### Monitoring Layer
- **Log Analytics**: Centralized logging and monitoring

## Deployment Pipeline

```mermaid
graph LR
    A[Terraform] -->|1. Provision| B[Azure Infrastructure]
    B -->|2. Deploy| C[Kubernetes Addons]
    C -->|3. Deploy| D[CTS Application]
    
    style A fill:#623ce4
    style B fill:#0078d4
    style C fill:#50e6ff
    style D fill:#00a4ef
```

## Traffic Flow

```mermaid
sequenceDiagram
    participant User
    participant WAF
    participant AGIC
    participant CTS
    participant PG
    participant KV

    User->>WAF: HTTPS Request
    WAF->>AGIC: Forward (if allowed)
    AGIC->>CTS: Route to Pod
    CTS->>KV: Fetch Secrets
    CTS->>PG: Query Database
    PG-->>CTS: Return Data
    CTS-->>AGIC: Response
    AGIC-->>WAF: Response
    WAF-->>User: HTTPS Response
```
