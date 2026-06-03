variable "project" {
  description = "Project name prefix for resource naming."
  type        = string
  default     = "shasi-tf-gcp"
}

variable "environment" {
  description = "Environment name."
  type        = string
}

variable "project_id" {
  description = "GCP project ID used by the Google provider."
  type        = string
}

variable "region" {
  description = "Primary GCP region."
  type        = string
}

variable "zone" {
  description = "Primary GCP zone."
  type        = string
}

variable "vpc_cidr" {
  description = "CIDR block for the overall VPC design."
  type        = string
}

variable "public_subnet_cidr" {
  description = "CIDR block for the public subnet."
  type        = string
}

variable "private_subnet_cidr" {
  description = "CIDR block for the private subnet."
  type        = string
}

variable "db_subnet_cidr" {
  description = "CIDR block for the database subnet."
  type        = string
}

variable "deploy_compute" {
  description = "Whether to deploy Compute Engine instances."
  type        = bool
  default     = false
}

variable "deploy_gke" {
  description = "Whether to deploy a GKE cluster."
  type        = bool
  default     = false
}

variable "deploy_database" {
  description = "Whether to deploy Cloud SQL."
  type        = bool
  default     = false
}

variable "deploy_storage" {
  description = "Whether to deploy a storage bucket."
  type        = bool
  default     = false
}

variable "deploy_bastion" {
  description = "Whether to deploy a bastion host."
  type        = bool
  default     = false
}

variable "vm_count" {
  description = "Number of compute instances."
  type        = number
  default     = 1
}

variable "machine_type" {
  description = "Machine type for compute instances."
  type        = string
  default     = "e2-micro"
}

variable "disk_size_gb" {
  description = "Disk size for compute instances."
  type        = number
  default     = 20
}

variable "image" {
  description = "Optional image override for compute instances."
  type        = string
  default     = ""
}

variable "image_os" {
  description = "Friendly OS selector for compute instances."
  type        = string
  default     = "ubuntu"
}

variable "assign_public_ip" {
  description = "Whether compute instances should receive public IPs."
  type        = bool
  default     = false
}

variable "node_count" {
  description = "Desired GKE node count."
  type        = number
  default     = 1
}

variable "node_min_count" {
  description = "Minimum GKE node count."
  type        = number
  default     = 1
}

variable "node_max_count" {
  description = "Maximum GKE node count."
  type        = number
  default     = 2
}

variable "node_machine_type" {
  description = "Machine type for GKE nodes."
  type        = string
  default     = "e2-medium"
}

variable "node_disk_size" {
  description = "Disk size for GKE nodes."
  type        = number
  default     = 50
}

variable "kubernetes_version" {
  description = "Desired Kubernetes version."
  type        = string
  default     = "1.29"
}

variable "release_channel" {
  description = "Release channel for GKE."
  type        = string
  default     = "REGULAR"
}

variable "cluster_ipv4_cidr" {
  description = "CIDR block for GKE pods."
  type        = string
  default     = "172.20.0.0/16"
}

variable "services_ipv4_cidr" {
  description = "CIDR block for GKE services."
  type        = string
  default     = "172.21.0.0/22"
}

variable "master_ipv4_cidr_block" {
  description = "CIDR block for the GKE control plane."
  type        = string
  default     = "172.16.0.0/28"
}

variable "db_engine" {
  description = "Database engine for Cloud SQL."
  type        = string
  default     = "postgres"
}

variable "db_tier" {
  description = "Cloud SQL machine tier."
  type        = string
  default     = "db-f1-micro"
}

variable "database_version" {
  description = "Optional Cloud SQL database version override."
  type        = string
  default     = null
}

variable "db_name" {
  description = "Application database name."
  type        = string
  default     = "appdb"
}

variable "db_user" {
  description = "Application database user."
  type        = string
  default     = "appuser"
}

variable "db_password" {
  description = "Application database password."
  type        = string
  sensitive   = true
  default     = "ChangeMe123!"
}

variable "db_disk_size" {
  description = "Cloud SQL disk size in GB."
  type        = number
  default     = 20
}

variable "bucket_name_suffix" {
  description = "Suffix for generated bucket names."
  type        = string
  default     = "artifacts"
}

variable "storage_class" {
  description = "Storage class for the bucket."
  type        = string
  default     = "STANDARD"
}

variable "bastion_public_key" {
  description = "SSH public key for the bastion host."
  type        = string
  default     = ""
}

variable "ssh_allowed_cidrs" {
  description = "CIDR blocks allowed to SSH to the bastion host."
  type        = list(string)
  default     = ["0.0.0.0/0"]
}

variable "bastion_machine_type" {
  description = "Machine type for the bastion host."
  type        = string
  default     = "e2-micro"
}

variable "bastion_image" {
  description = "Source image for the bastion host."
  type        = string
  default     = "debian-cloud/debian-12"
}

variable "bastion_ssh_user" {
  description = "SSH user name for the bastion host."
  type        = string
  default     = "debian"
}
