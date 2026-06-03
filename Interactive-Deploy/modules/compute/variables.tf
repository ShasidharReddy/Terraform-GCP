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
  description = "GCP zone for the instances."
  type        = string
}

variable "network_self_link" {
  description = "VPC network self link."
  type        = string
}

variable "subnetwork_self_link" {
  description = "Subnet self link for the instances."
  type        = string
}

variable "vm_count" {
  description = "Number of compute instances to create."
  type        = number
  default     = 1

  validation {
    condition     = var.vm_count >= 1 && var.vm_count <= 10
    error_message = "vm_count must be between 1 and 10."
  }
}

variable "machine_type" {
  description = "Machine type for compute instances."
  type        = string
  default     = "e2-micro"
}

variable "disk_size_gb" {
  description = "Boot disk size in GB."
  type        = number
  default     = 20
}

variable "image" {
  description = "Optional fully qualified image override."
  type        = string
  default     = ""
}

variable "image_os" {
  description = "Friendly operating system selector."
  type        = string
  default     = "ubuntu"
}

variable "assign_public_ip" {
  description = "Whether to assign public IP addresses to the instances."
  type        = bool
  default     = false
}

variable "tags" {
  description = "Labels applied to compute instances."
  type        = map(string)
  default     = {}
}
