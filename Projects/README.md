# Terraform GCP Projects

This folder contains project-style labs that combine multiple Terraform concepts into end-to-end Google Cloud deployments.

## Projects Overview

### 1. i27 VM Static IP Project
Folder: `Projects/i27-vm-static-ip-project/`

Focus areas:
- Custom VPC and subnet creation
- Static public IP assignment
- Startup script usage
- Single VM deployment in a defined zone

### 2. Infra with Provisioners
Folder: `Projects/Infra-with-provisioners/`

Focus areas:
- VPC, subnet, and firewall creation
- Multiple VM deployment from a map input
- `file` and `remote-exec` provisioners
- SSH key generation with Terraform resources

### 3. Jenkins Infra
Folder: `Projects/jenkins-infra/`

Focus areas:
- Dedicated Jenkins VPC and subnet
- Firewall rules for SSH and Jenkins UI
- Master and slave VM layout
- Startup scripts and remote bootstrapping

### 4. VPC Peering
Folder: `Projects/VPC-Peering/`

Focus areas:
- Two custom VPC networks
- One subnet in each VPC
- Firewall rules for SSH, HTTP, and ICMP
- One VM in each network
- Bidirectional VPC peering

## VPC Peering Architecture
```mermaid
flowchart TD
    Internet[Ingress 0.0.0.0/0] --> FW1[Firewall rules for VPC 1]
    Internet --> FW2[Firewall rules for VPC 2]

    subgraph V1["VPC 1: vpc-network-1"]
        S1["Subnet: 10.0.0.0/16"]
        VM1["VM: vm-instance-vpc1"]
        S1 --> VM1
        FW1 --> VM1
    end

    subgraph V2["VPC 2: vpc-network-2"]
        S2["Subnet: 10.1.0.0/16"]
        VM2["VM: vm-instance-vpc2"]
        S2 --> VM2
        FW2 --> VM2
    end

    S1 <--> P1[Peering request: vpc1-to-vpc2]
    P1 <--> P2[Peering request: vpc2-to-vpc1]
    P2 <--> S2
```

## VPC Peering Traffic Flow
```mermaid
sequenceDiagram
    participant VM1 as VM in VPC 1
    participant VPC1 as VPC 1 routing
    participant Peer as VPC peering
    participant VPC2 as VPC 2 routing
    participant VM2 as VM in VPC 2

    VM1->>VPC1: Send SSH, HTTP, or ICMP traffic
    VPC1->>Peer: Route to peered CIDR
    Peer->>VPC2: Forward packet
    VPC2->>VM2: Deliver traffic to target VM
    VM2-->>VM1: Return response
```

## Suggested Order
1. Start with `i27-vm-static-ip-project` for core networking and compute
2. Move to `Infra-with-provisioners` to understand imperative bootstrapping
3. Explore `jenkins-infra` for multi-instance patterns
4. Finish with `VPC-Peering` for multi-network architecture
