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

provider "google" {
  project = var.project_id
  region  = var.region
  zone    = var.zone
}

locals {
  # Use terraform.workspace to derive environment when using workspaces
  env = coalesce(terraform.workspace != "default" ? terraform.workspace : null, var.environment)

  common_labels = {
    project     = var.project
    environment = local.env
    managed_by  = "terraform"
    stack       = "interactive-deploy"
    repository  = "Terraform-GCP"
    workspace   = terraform.workspace
  }
}

module "vpc" {
  source              = "../../modules/vpc"
  project_id          = var.project_id
  project             = var.project
  environment         = var.environment
  region              = var.region
  vpc_cidr            = var.vpc_cidr
  public_subnet_cidr  = var.public_subnet_cidr
  private_subnet_cidr = var.private_subnet_cidr
  db_subnet_cidr      = var.db_subnet_cidr
}

module "compute" {
  count                = var.deploy_compute ? 1 : 0
  source               = "../../modules/compute"
  project_id           = var.project_id
  project              = var.project
  environment          = var.environment
  zone                 = var.zone
  network_self_link    = module.vpc.network_self_link
  subnetwork_self_link = module.vpc.private_subnet_self_link
  vm_count             = var.vm_count
  machine_type         = var.machine_type
  disk_size_gb         = var.disk_size_gb
  image                = var.image
  image_os             = var.image_os
  assign_public_ip     = var.assign_public_ip
  tags                 = local.common_labels
}

module "gke" {
  count                  = var.deploy_gke ? 1 : 0
  source                 = "../../modules/gke"
  project_id             = var.project_id
  project                = var.project
  environment            = var.environment
  region                 = var.region
  network_self_link      = module.vpc.network_self_link
  subnetwork_self_link   = module.vpc.private_subnet_self_link
  kubernetes_version     = var.kubernetes_version
  machine_type           = var.node_machine_type
  node_count             = var.node_count
  node_min_count         = var.node_min_count
  node_max_count         = var.node_max_count
  node_disk_size         = var.node_disk_size
  release_channel        = var.release_channel
  cluster_ipv4_cidr      = var.cluster_ipv4_cidr
  services_ipv4_cidr     = var.services_ipv4_cidr
  master_ipv4_cidr_block = var.master_ipv4_cidr_block
  tags                   = local.common_labels
}

module "database" {
  count                     = var.deploy_database ? 1 : 0
  source                    = "../../modules/database"
  project_id                = var.project_id
  project                   = var.project
  environment               = var.environment
  region                    = var.region
  engine                    = var.db_engine
  db_name                   = var.db_name
  db_user                   = var.db_user
  db_password               = var.db_password
  tier                      = var.db_tier
  database_version          = var.database_version
  disk_size                 = var.db_disk_size
  private_network_self_link = module.vpc.network_self_link
  tags                      = local.common_labels
}

module "storage" {
  count              = var.deploy_storage ? 1 : 0
  source             = "../../modules/storage"
  project_id         = var.project_id
  project            = var.project
  environment        = var.environment
  region             = var.region
  bucket_name_suffix = var.bucket_name_suffix
  storage_class      = var.storage_class
  tags               = local.common_labels
}

module "bastion" {
  count                = var.deploy_bastion ? 1 : 0
  source               = "../../modules/bastion"
  project_id           = var.project_id
  project              = var.project
  environment          = var.environment
  zone                 = var.zone
  network_self_link    = module.vpc.network_self_link
  subnetwork_self_link = module.vpc.public_subnet_self_link
  public_key           = var.bastion_public_key
  allowed_ssh_cidrs    = var.ssh_allowed_cidrs
  machine_type         = var.bastion_machine_type
  image                = var.bastion_image
  ssh_user             = var.bastion_ssh_user
  tags                 = local.common_labels
}
