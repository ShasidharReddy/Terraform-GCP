# Terraform Data Sources on GCP

## What Are Data Sources?
Data sources let Terraform read information that already exists outside the current configuration or is computed by a provider. Unlike `resource` blocks, `data` blocks do not create or manage infrastructure. They are used to look up values and feed them into other resources.

Use data sources when you need to:
- discover zones, regions, or images
- read project or client metadata
- reference existing networks, subnets, or service accounts
- avoid hardcoding values that may vary by project or region

Basic syntax:

```hcl
data "google_compute_zones" "available" {
  region = var.region
}
```

## Common GCP Data Sources
- `google_compute_zones`: list available zones in a region
- `google_compute_image`: find an image or image family
- `google_client_config`: get current project and authenticated account details
- `google_project`: read metadata for an existing GCP project
- `google_compute_network`: reference an existing VPC network
- `google_compute_subnetwork`: reference an existing subnet
- `google_service_account`: read an existing service account

## Example 1: Discover Zones Dynamically
This repository already uses zone discovery in `09-Data-Sources/main.tf`.

```hcl
data "google_compute_zones" "available_zones" {
  region = var.region
}

resource "google_compute_instance" "web_server_instance" {
  count        = 2
  name         = "web-server-instance-${count.index + 1}"
  machine_type = "e2-medium"
  zone         = data.google_compute_zones.available_zones.names[count.index]

  boot_disk {
    initialize_params {
      image = "projects/ubuntu-os-cloud/global/images/family/ubuntu-2204-lts"
    }
  }

  network_interface {
    subnetwork = google_compute_subnetwork.tf_subnet.self_link
    access_config {}
  }
}
```

## Example 2: Read Authenticated Project Details

```hcl
data "google_client_config" "current" {}

data "google_project" "active" {
  project_id = data.google_client_config.current.project
}

output "active_project_number" {
  value = data.google_project.active.number
}
```

## Example 3: Use the Latest Image Family

```hcl
data "google_compute_image" "ubuntu" {
  family  = "ubuntu-2204-lts"
  project = "ubuntu-os-cloud"
}

resource "google_compute_instance" "app" {
  name         = "app-vm"
  machine_type = "e2-medium"
  zone         = "us-central1-a"

  boot_disk {
    initialize_params {
      image = data.google_compute_image.ubuntu.self_link
    }
  }

  network_interface {
    subnetwork = google_compute_subnetwork.tf_subnet.self_link
    access_config {}
  }
}
```

## Example 4: Reference Existing Networking

```hcl
data "google_compute_network" "shared_vpc" {
  name = "shared-services-vpc"
}

data "google_compute_subnetwork" "shared_subnet" {
  name   = "shared-services-subnet"
  region = var.region
}
```

This is useful when your team manages foundational networking separately and your Terraform code only deploys workloads into those existing resources.

## Best Practices
- Prefer data sources over hardcoded identifiers when values can change
- Keep names and filters specific to avoid ambiguous lookups
- Use outputs to inspect looked-up values during learning
- Remember that data sources read existing infrastructure; they do not create it
- Combine data sources with modules and variables for reusable patterns

## Summary
Data sources make Terraform configurations more dynamic and environment-aware. In GCP, they are especially helpful for discovering zones, images, project metadata, and existing shared infrastructure.
