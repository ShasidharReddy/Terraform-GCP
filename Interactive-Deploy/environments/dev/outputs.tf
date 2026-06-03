output "vpc_name" {
  description = "VPC network name."
  value       = module.vpc.network_name
}

output "public_subnet_name" {
  description = "Public subnet name."
  value       = module.vpc.public_subnet_name
}

output "private_subnet_name" {
  description = "Private subnet name."
  value       = module.vpc.private_subnet_name
}

output "database_subnet_name" {
  description = "Database subnet name."
  value       = module.vpc.db_subnet_name
}

output "compute_instance_names" {
  description = "Compute instance names."
  value       = try(module.compute[0].instance_names, [])
}

output "compute_private_ips" {
  description = "Compute private IPs."
  value       = try(module.compute[0].private_ips, [])
}

output "compute_public_ips" {
  description = "Compute public IPs when enabled."
  value       = try(module.compute[0].public_ips, [])
}

output "gke_cluster_name" {
  description = "GKE cluster name."
  value       = try(module.gke[0].cluster_name, null)
}

output "gke_cluster_endpoint" {
  description = "GKE cluster endpoint."
  value       = try(module.gke[0].cluster_endpoint, null)
}

output "gke_kubeconfig_command" {
  description = "Command to fetch kubeconfig for GKE."
  value       = try(module.gke[0].kubeconfig_command, null)
}

output "database_instance_name" {
  description = "Cloud SQL instance name."
  value       = try(module.database[0].instance_name, null)
}

output "database_private_ip" {
  description = "Cloud SQL private IP address."
  value       = try(module.database[0].private_ip, null)
}

output "database_connection_string" {
  description = "Sensitive Cloud SQL connection string."
  value       = try(module.database[0].connection_string, null)
  sensitive   = true
}

output "storage_bucket_name" {
  description = "Storage bucket name."
  value       = try(module.storage[0].bucket_name, null)
}

output "storage_bucket_url" {
  description = "Storage bucket URL."
  value       = try(module.storage[0].bucket_url, null)
}

output "bastion_public_ip" {
  description = "Bastion public IP address."
  value       = try(module.bastion[0].public_ip, null)
}

output "bastion_ssh_command" {
  description = "SSH command for the bastion host."
  value       = try(module.bastion[0].ssh_command, null)
}
