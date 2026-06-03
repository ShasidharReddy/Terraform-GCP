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
  description = "GCP region for subnets and router."
  type        = string
}

variable "vpc_cidr" {
  description = "CIDR block used to model the VPC address space."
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
