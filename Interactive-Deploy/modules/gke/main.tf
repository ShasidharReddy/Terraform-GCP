terraform {
  required_version = ">= 1.5.0"

  required_providers {
    google = {
      source  = "hashicorp/google"
      version = "~> 5.0"
    }
  }
}

resource "google_container_cluster" "this" {
  name                     = "${var.project}-${var.environment}-gke"
  project                  = var.project_id
  location                 = var.region
  network                  = var.network_self_link
  subnetwork               = var.subnetwork_self_link
  remove_default_node_pool = true
  initial_node_count       = 1
  networking_mode          = "VPC_NATIVE"
  min_master_version       = var.kubernetes_version

  ip_allocation_policy {
    cluster_ipv4_cidr_block  = var.cluster_ipv4_cidr
    services_ipv4_cidr_block = var.services_ipv4_cidr
  }

  private_cluster_config {
    enable_private_nodes    = true
    enable_private_endpoint = false
    master_ipv4_cidr_block  = var.master_ipv4_cidr_block
  }

  release_channel {
    channel = var.release_channel
  }

  workload_identity_config {
    workload_pool = "${var.project_id}.svc.id.goog"
  }

  resource_labels = var.tags
}

resource "google_container_node_pool" "primary" {
  name       = "${var.project}-${var.environment}-np"
  project    = var.project_id
  location   = var.region
  cluster    = google_container_cluster.this.name
  node_count = var.node_count

  autoscaling {
    min_node_count = var.node_min_count
    max_node_count = var.node_max_count
  }

  node_config {
    machine_type = var.machine_type
    disk_size_gb = var.node_disk_size
    oauth_scopes = ["https://www.googleapis.com/auth/cloud-platform"]
    labels       = var.tags
    tags         = ["gke-node", "${var.project}-${var.environment}"]
  }

  management {
    auto_repair  = true
    auto_upgrade = true
  }
}
