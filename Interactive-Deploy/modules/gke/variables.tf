variable "project_id" {
  description = "GCP project ID."
  type        = string
}

variable "project" {
  description = "Project name prefix."
  type        = string
}

variable "environment" {
  description = "Environment name."
  type        = string
}

variable "region" {
  description = "Region for the GKE cluster."
  type        = string
}

variable "network_self_link" {
  description = "VPC network self link."
  type        = string
}

variable "subnetwork_self_link" {
  description = "Subnet self link for the GKE cluster."
  type        = string
}

variable "kubernetes_version" {
  description = "GKE control plane version."
  type        = string
  default     = "1.29"
}

variable "machine_type" {
  description = "Machine type for worker nodes."
  type        = string
  default     = "e2-medium"
}

variable "node_count" {
  description = "Desired node count."
  type        = number
  default     = 2

  validation {
    condition     = var.node_count >= 1 && var.node_count <= 5
    error_message = "node_count must be between 1 and 5."
  }
}

variable "node_min_count" {
  description = "Minimum node count for autoscaling."
  type        = number
  default     = 1
}

variable "node_max_count" {
  description = "Maximum node count for autoscaling."
  type        = number
  default     = 3
}

variable "node_disk_size" {
  description = "Disk size for each worker node."
  type        = number
  default     = 50
}

variable "release_channel" {
  description = "GKE release channel."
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
  description = "CIDR block for the private control plane."
  type        = string
  default     = "172.16.0.0/28"
}

variable "tags" {
  description = "Labels applied to the cluster and nodes."
  type        = map(string)
  default     = {}
}
