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
  description = "Bucket location."
  type        = string
}

variable "bucket_name_suffix" {
  description = "Suffix used when generating the bucket name."
  type        = string
  default     = "artifacts"
}

variable "storage_class" {
  description = "Storage class for the bucket."
  type        = string
  default     = "STANDARD"
}

variable "tags" {
  description = "Labels applied to the bucket."
  type        = map(string)
  default     = {}
}
