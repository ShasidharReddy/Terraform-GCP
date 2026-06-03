terraform {
  required_version = ">= 1.5.0"

  required_providers {
    google = {
      source  = "hashicorp/google"
      version = "~> 5.0"
    }
    random = {
      source  = "hashicorp/random"
      version = "~> 3.6"
    }
  }
}

locals {
  engine_map = {
    postgres = "POSTGRES_14"
    mysql    = "MYSQL_8_0"
  }
  port_map = {
    postgres = 5432
    mysql    = 3306
  }
  db_version = var.database_version != null ? var.database_version : local.engine_map[var.engine]
}

resource "random_id" "suffix" {
  byte_length = 3
}

resource "google_compute_global_address" "private_service_access" {
  name          = "${var.project}-${var.environment}-sql-range"
  project       = var.project_id
  purpose       = "VPC_PEERING"
  address_type  = "INTERNAL"
  prefix_length = 16
  network       = var.private_network_self_link
}

resource "google_service_networking_connection" "private_vpc_connection" {
  network                 = var.private_network_self_link
  service                 = "servicenetworking.googleapis.com"
  reserved_peering_ranges = [google_compute_global_address.private_service_access.name]
}

resource "google_sql_database_instance" "this" {
  name                = "${var.project}-${var.environment}-sql-${random_id.suffix.hex}"
  project             = var.project_id
  region              = var.region
  database_version    = local.db_version
  deletion_protection = var.environment == "prod"

  settings {
    tier            = var.tier
    disk_size       = var.disk_size
    disk_autoresize = true

    backup_configuration {
      enabled                        = true
      binary_log_enabled             = var.engine == "mysql"
      point_in_time_recovery_enabled = var.engine == "postgres"
    }

    ip_configuration {
      ipv4_enabled    = false
      private_network = var.private_network_self_link
    }

    user_labels = var.tags
  }

  depends_on = [google_service_networking_connection.private_vpc_connection]
}

resource "google_sql_database" "this" {
  name     = var.db_name
  project  = var.project_id
  instance = google_sql_database_instance.this.name
}

resource "google_sql_user" "this" {
  project  = var.project_id
  instance = google_sql_database_instance.this.name
  name     = var.db_user
  password = var.db_password
}
