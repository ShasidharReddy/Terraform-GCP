terraform {
  required_version = ">= 1.5.0"

  required_providers {
    google = {
      source  = "hashicorp/google"
      version = "~> 5.0"
    }
  }
}

resource "google_compute_firewall" "bastion_ssh" {
  name    = "${var.project}-${var.environment}-bastion-ssh"
  project = var.project_id
  network = var.network_self_link

  allow {
    protocol = "tcp"
    ports    = ["22"]
  }

  source_ranges = var.allowed_ssh_cidrs
  target_tags   = ["bastion"]
}

resource "google_compute_instance" "this" {
  name         = "${var.project}-${var.environment}-bastion"
  project      = var.project_id
  zone         = var.zone
  machine_type = var.machine_type
  tags         = ["bastion"]
  labels       = var.tags

  boot_disk {
    initialize_params {
      image = var.image
      size  = 10
      type  = "pd-balanced"
    }
  }

  metadata = {
    ssh-keys = "${var.ssh_user}:${trimspace(var.public_key)}"
  }

  network_interface {
    network    = var.network_self_link
    subnetwork = var.subnetwork_self_link

    access_config {}
  }

  service_account {
    scopes = ["https://www.googleapis.com/auth/cloud-platform"]
  }
}
