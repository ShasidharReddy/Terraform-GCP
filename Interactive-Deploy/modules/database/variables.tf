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
  description = "Region for Cloud SQL."
  type        = string
}

variable "engine" {
  description = "Database engine to deploy."
  type        = string
  default     = "postgres"

  validation {
    condition     = contains(["postgres", "mysql"], var.engine)
    error_message = "engine must be postgres or mysql."
  }
}

variable "db_name" {
  description = "Initial database name."
  type        = string
}

variable "db_user" {
  description = "Database user name."
  type        = string
}

variable "db_password" {
  description = "Database user password."
  type        = string
  sensitive   = true
}

variable "tier" {
  description = "Cloud SQL machine tier."
  type        = string
  default     = "db-f1-micro"
}

variable "database_version" {
  description = "Optional explicit database version override."
  type        = string
  default     = null
}

variable "disk_size" {
  description = "Cloud SQL disk size in GB."
  type        = number
  default     = 20
}

variable "private_network_self_link" {
  description = "VPC self link for private service access."
  type        = string
}

variable "tags" {
  description = "Labels applied to Cloud SQL resources."
  type        = map(string)
  default     = {}
}
