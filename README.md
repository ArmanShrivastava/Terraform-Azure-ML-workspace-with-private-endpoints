# Terraform-Azure-ML-workspace-with-private-endpoints
A Terraform module that provisions a fully network-isolated Azure Machine Learning workspace (Key Vault, ACR, Storage, App Insights), with private endpoints on every service, a VNet with dedicated subnets, correctly wired private DNS zones, an in-VNet compute cluster with no public IP, and RBAC via managed identity — then runs a real training job .


azureml-private-tf/
├── terraform/  (versions, variables, locals, network, dns, storage, keyvault, acr,
│                workspace, compute, rbac, dns_resolver, vpn, jumpbox, outputs, tfvars)
└── training/   (train.py, job.yml, conda.yml)

---
┌─────────────────┐
   YOU (laptop)  ──OpenVPN / Entra ID──►│  VPN Gateway    │
        │                               │  (VpnGw1, P2S)  │
        │  DNS query: *.privatelink.*   └────────┬────────┘
        ▼                                        ▼
┌──────────────────────────────────────────────────────────────────────────────────────┐
│ Resource Group:  amlpvt-rg          VNet 10.20.0.0/16                                  |
│ ┌────────────────┐ ┌────────────────┐ ┌──────────────┐ ┌────────────┐ ┌──────────────┐ │
│ │ GatewaySubnet  │ │ snet-pe        │ │ snet-compute │ │ snet-dns-  │ │ snet-jumpbox │ │
│ │ 10.20.5.0/27   │ │ 10.20.1.0/24   │ │ 10.20.2.0/24 │ │ resolver   │ │ 10.20.3.0/24 │ │
│ │ VPN Gateway    │ │ Private        │ │ ML compute   │ │ 10.20.4/28 │ │ (optional    │ │
│ │                │ │ Endpoints:     │ │ cluster      │ │            │ │  agent VM)   │ │
│ │                │ │  • ML ws       │ │ (no pub IP)  │ │ DNS        │ └──────────────┘ │
│ │                │ │  • Key Vault   │ │     │        │ │ Private    │◄── client DNS    │
│ │                │ │  • ACR         │ │     ▼ egress │ │ Resolver   │    points here   │
│ │                │ │  • Storage     │ │  NAT Gateway─┼─┼──► internet│                  │
│ │                │ │    (blob+file) │ │  (+ Std PIP) │ │  (images)  │                  │
│ └────────────────┘ └───────┬────────┘ └──────────────┘ └────────────┘                  │
│   Private DNS zones (VNet-linked, registration off):                                   │
│     privatelink.api.azureml.ms          privatelink.vaultcore.azure.net                │
│     privatelink.notebooks.azure.net     privatelink.azurecr.io                         │
│     privatelink.blob.core.windows.net   privatelink.file.core.windows.net              │
│                                                                                        │
│   PaaS (public access OFF, default-deny):                                              │
│   ┌───────────────┐ ┌───────────────┐ ┌───────────────┐ ┌─────────────────────────┐    │
│   │ ML Workspace  │ │ Key Vault     │ │ ACR (Premium) │ │ Storage (StorageV2)     │    │
│   │ +System MI ───┼─┤ RBAC auth     │ │ admin=off     │ │ blob + file shares      │    │
│   │   ├─AcrPull/Push──────────────────► ACR                                            │   
│   │   ├─KV Administrator──────────────► Key Vault                                      │   
│   │   └─Storage Blob/File Contributor─► Storage                                        │   
│   └───────────────┘ ┌───────────────┐ ┌──────────────────────┐                         │
│                     │ App Insights  │─┤ Log Analytics ws     │ (telemetry backend)     │
│                     └───────────────┘ └──────────────────────┘                         │
└──────────────────────────────────────────────────────────────────────────────────────  ┘

Control plane (provisioning) = public ARM  → works from laptop directly.
Data plane (jobs/KV/storage)  = private     → reachable only via VPN + DNS Resolver.

Note -  PE creates the A record in the private zone, and the private zone is linked to the VNet so in-VNet resolvers return that record. Miss the link and everything silently resolves public and breaks. 


Internet ──tunnel──►┌─GatewaySubnet─┐
   (your laptop)       │   VPN GW      │
                       └──────┬────────┘
            VPN clients 172.16.0.0/24 (routable into all subnets below)
                              │
        ┌─────────────────────┼──────────────────────┬───────────────┐
        ▼                     ▼                       ▼               ▼
  ┌──────────┐         ┌───────────────┐       ┌──────────────┐ ┌──────────┐
  │ snet-pe  │◄────────│ snet-compute  │       │ snet-dns-    │ │ snet-    │
  │ (PEs)    │  VNet   │ (cluster)     │──┐    │ resolver     │ │ jumpbox  │
  └────┬─────┘  route  └───────────────┘  │    └──────┬───────┘ └────┬─────┘
       │ Private Link              NAT GW │           │ forwards     │
       ▼ (MS backbone)                    ▼           ▼ to           │ VNet
  ┌─────────────────────────┐        Internet   168.63.129.16        │ route
  │ ML ws · KV · ACR · Stg   │   (image pulls)   (Azure DNS)─────────┘
  └─────────────────────────┘
        ▲
        └── all 6 private DNS zones are LINKED to the whole VNet (dashed, control-plane)