<div align="center">
<pre>
┌─────────────────────────────────────────────────┐
│                                                 │
│          SHASI-TERRAFORM-GCP                    │
│          Infrastructure as Code                 │
│          with Google Cloud Platform             │
│                                                 │
│    ┌──────────┐  ┌──────┐  ┌──────────┐        │
│    │ Terraform│─▶│ Plan │─▶│  Apply   │        │
│    └──────────┘  └──────┘  └──────────┘        │
│                                                 │
│    From Basics to Production-Ready IaC          │
│                                                 │
└─────────────────────────────────────────────────┘
</pre>
</div>

A hands-on Terraform + Google Cloud learning repository that moves from installation and providers to modules, state operations, provisioners, and real project labs.

## Table of Contents
- [Prerequisites](#prerequisites)
- [Quick Start](#quick-start)
- [Interactive Deploy](#interactive-deploy)
- [Learning Path](#learning-path)
- [Terraform Workflow](#terraform-workflow)
- [GCP Architecture](#gcp-architecture)
- [01 - Installation](#section-01)
- [02 - Providers](#section-02)
- [03 - Terraform Workflow](#section-03)
- [04 - Terraform Resources](#section-04)
- [05 - Terraform Settings](#section-05)
- [06 - Resource Behaviors](#section-06)
- [07 - Input Variables](#section-07)
- [08 - Terraform Meta-Arguments](#section-08)
- [09 - Data Sources](#section-09)
- [10 - Local Values](#section-10)
- [11 - Workspaces](#section-11)
- [12 - State, Drift, Taint, and Import](#section-12)
- [13 - Terraform Provisioners](#section-13)
- [14 - Terraform Modules](#section-14)
- [15 - Private Modules](#section-15)
- [Projects](#projects)
- [Official Documentation](#official-documentation)

## Prerequisites
Before running any example, make sure you have:

- A Google Cloud Platform account and an active project
- Terraform installed locally
- Google Cloud CLI (`gcloud`) installed and authenticated
- Billing enabled for the target GCP project when using billable resources
- Enough IAM permissions to create networking, compute, and IAM resources

Example local checks:

```bash
terraform version
gcloud version
gcloud auth application-default login
gcloud config set project YOUR_PROJECT_ID
```

## Quick Start
1. Clone the repository and move into it.
2. Authenticate to Google Cloud with Application Default Credentials.
3. Pick a lesson folder.
4. Initialize Terraform.
5. Validate, plan, and apply.
6. Destroy resources when done.

```bash
git clone https://github.com/<your-org>/Terraform-GCP.git
cd Terraform-GCP

gcloud auth application-default login
gcloud config set project YOUR_PROJECT_ID

cd 02-Providers
terraform init
terraform validate
terraform plan -var="project_id=YOUR_PROJECT_ID"
terraform apply -var="project_id=YOUR_PROJECT_ID"
terraform destroy -var="project_id=YOUR_PROJECT_ID"
```

## Interactive Deploy
For a guided GCP infrastructure workflow, use [`Interactive-Deploy/`](Interactive-Deploy/). It includes interactive deploy, destroy, and validate scripts plus reusable Terraform modules for VPC, compute, GKE, Cloud SQL, storage, and bastion access.

```bash
cd Interactive-Deploy
make deploy
```

See [`Interactive-Deploy/README.md`](Interactive-Deploy/README.md) for the full walkthrough and architecture diagrams.

## Learning Path
```mermaid
flowchart LR
    A[01 Installation] --> B[02 Providers]
    B --> C[03 Workflow]
    C --> D[04 Resources]
    D --> E[05 Settings]
    E --> F[06 Resource Behaviors]
    F --> G[07 Input Variables]
    G --> H[08 Meta-Arguments]
    H --> I[09 Data Sources]
    I --> J[10 Locals]
    J --> K[11 Workspaces]
    K --> L[12 State Operations]
    L --> M[13 Provisioners]
    M --> N[14 Modules]
    N --> O[15 Private Modules]
    O --> P[Projects]
```

## Terraform Workflow
```mermaid
flowchart LR
    A[Write Terraform code] --> B[terraform init]
    B --> C[terraform validate]
    C --> D[terraform plan]
    D --> E[terraform apply]
    E --> F[Verify in GCP]
    F --> G[terraform destroy]
```

## GCP Architecture
```mermaid
flowchart TD
    Dev[Developer Terminal] --> GC[gcloud CLI]
    Dev --> TF[Terraform CLI]
    GC --> ADC[Application Default Credentials]
    TF --> Provider[hashicorp/google provider]
    ADC --> Provider
    TF --> State[Terraform state]
    Provider --> Project[GCP Project]
    Project --> Net[VPC networks and subnets]
    Project --> FW[Firewall rules]
    Project --> VM[Compute Engine VMs]
    Project --> DS[Data sources and metadata lookups]
    Project --> Mod[Reusable modules and project labs]
```

<a id="section-01"></a>
## 01 - Installation
Folder: `01-installation/`

Platform-specific setup guides for Terraform and `gcloud` on macOS, Linux, and Windows. Start here to prepare your workstation before touching any infrastructure code.

<a id="section-02"></a>
## 02 - Providers
Folder: `02-Providers/`

Introduces Terraform provider blocks, version pinning, and Google provider configuration. Use this section to understand how Terraform talks to GCP APIs.

<a id="section-03"></a>
## 03 - Terraform Workflow
Folder: `03-Terraform-Workflow/`

Covers the core lifecycle: `init`, `validate`, `plan`, `apply`, and `destroy`. This section explains the repeatable workflow used across the rest of the repository.

<a id="section-04"></a>
## 04 - Terraform Resources
Folder: `04-Terraform-Resources/`

Demonstrates how to define GCP resources such as VPCs and firewall rules with `.tf` manifests. This is the foundation for authoring real infrastructure.

<a id="section-05"></a>
## 05 - Terraform Settings
Folder: `05-Terraform-Settings/`

Explains the `terraform` block, required versions, and provider requirements. Use it to understand how Terraform settings shape execution behavior.

<a id="section-06"></a>
## 06 - Resource Behaviors
Folder: `06-resource-behaviors/`

Shows how Terraform handles create, update, replace, and dependency-driven changes. Helpful for understanding what happens when resource arguments change.

<a id="section-07"></a>
## 07 - Input Variables
Folder: `07-Input-Variables/`

Covers defaults, prompts, environment variables, tfvars files, validation, sensitive values, and advanced types like lists, maps, objects, and list(object).

<a id="section-08"></a>
## 08 - Terraform Meta-Arguments
Folder: `08-Terraform-MetaArguments/`

Focuses on `provider`, `count`, `for_each`, `depends_on`, and `lifecycle`. These patterns help scale from single resources to reusable and controlled deployments.

<a id="section-09"></a>
## 09 - Data Sources
Folder: `09-Data-Sources/`

Explains how to read information that already exists in GCP without managing it as a Terraform resource. Includes examples such as zone discovery and provider metadata lookups.

<a id="section-10"></a>
## 10 - Local Values
Folder: `10-Local-Values/`

Introduces `locals` for naming conventions, derived values, and cleaner expressions. This section helps reduce repetition in larger configurations.

<a id="section-11"></a>
## 11 - Workspaces
Folders: `11-Workspaces/`, `workspaces/`

Shows how Terraform workspaces can separate environments while reusing the same codebase. Useful for lightweight environment isolation during learning.

<a id="section-12"></a>
## 12 - State, Drift, Taint, and Import
Folder: `12-Terraform-state-drift-taint-import/`

Covers operational Terraform concepts: handling drift, forcing recreation with taint-style workflows, and importing existing infrastructure into state.

<a id="section-13"></a>
## 13 - Terraform Provisioners
Folder: `13-Terraform-Provisioners/`

Documents `local-exec`, `remote-exec`, and `file` provisioners, along with safer alternatives such as startup scripts and cloud-init. Use this only when you cannot solve the problem declaratively.

<a id="section-14"></a>
## 14 - Terraform Modules
Folder: `14-Terraform-Modules/`

Introduces module composition with reusable VPC, subnet, and compute modules plus consuming applications. This section is the bridge from examples to scalable design.

<a id="section-15"></a>
## 15 - Private Modules
Folder: `15-Terraform-Modules_Private/`

Builds on module usage with environment-specific tfvars and private module patterns. Useful for organizing production-style configurations.

## Projects
Folder: `Projects/`

Real-world practice labs that combine concepts from the numbered sections.

- `i27-vm-static-ip-project/`: custom VPC, subnets, a VM, and a static public IP
- `Infra-with-provisioners/`: network + compute example that demonstrates provisioner usage
- `jenkins-infra/`: Jenkins master/agent style infrastructure with startup scripts
- `VPC-Peering/`: two VPCs, subnets, firewall rules, instances, and bidirectional peering

See [Projects/README.md](Projects/README.md) for project-specific diagrams and summaries.

## Official Documentation
- [Terraform Documentation](https://developer.hashicorp.com/terraform/docs)
- [Terraform Language Documentation](https://developer.hashicorp.com/terraform/language)
- [Terraform Google Provider](https://registry.terraform.io/providers/hashicorp/google/latest/docs)
- [Terraform Provisioners](https://developer.hashicorp.com/terraform/language/resources/provisioners/syntax)
- [Terraform Data Sources](https://developer.hashicorp.com/terraform/language/data-sources)
- [Terraform Modules](https://developer.hashicorp.com/terraform/language/modules)
- [Terraform State](https://developer.hashicorp.com/terraform/language/state)
- [Google Cloud Documentation](https://cloud.google.com/docs)
- [Google Cloud CLI Documentation](https://cloud.google.com/sdk/gcloud)
- [Application Default Credentials](https://cloud.google.com/docs/authentication/provide-credentials-adc)
- [VPC Networks Overview](https://cloud.google.com/vpc/docs/vpc)
- [Compute Engine Documentation](https://cloud.google.com/compute/docs)
