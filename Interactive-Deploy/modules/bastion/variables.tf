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

variable "zone" {
  description = "Zone for the bastion host."
  type        = string
}

variable "network_self_link" {
  description = "VPC network self link."
  type        = string
}

variable "subnetwork_self_link" {
  description = "Public subnet self link for the bastion host."
  type        = string
}

variable "public_key" {
  description = "SSH public key for bastion login."
  type        = string
}

variable "allowed_ssh_cidrs" {
  description = "CIDR ranges allowed to SSH to the bastion."
  type        = list(string)
  default     = ["0.0.0.0/0"]
}

variable "machine_type" {
  description = "Machine type for the bastion host."
  type        = string
  default     = "e2-micro"
}

variable "image" {
  description = "Source image for the bastion host."
  type        = string
  default     = "debian-cloud/debian-12"
}

variable "ssh_user" {
  description = "SSH user name for metadata injection."
  type        = string
  default     = "debian"
}

variable "tags" {
  description = "Labels applied to the bastion host."
  type        = map(string)
  default     = {}
}
