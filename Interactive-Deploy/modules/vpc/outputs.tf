output "network_name" {
  description = "VPC network name."
  value       = google_compute_network.this.name
}

output "network_self_link" {
  description = "VPC network self link."
  value       = google_compute_network.this.self_link
}

output "public_subnet_name" {
  description = "Public subnet name."
  value       = google_compute_subnetwork.public.name
}

output "public_subnet_self_link" {
  description = "Public subnet self link."
  value       = google_compute_subnetwork.public.self_link
}

output "private_subnet_name" {
  description = "Private subnet name."
  value       = google_compute_subnetwork.private.name
}

output "private_subnet_self_link" {
  description = "Private subnet self link."
  value       = google_compute_subnetwork.private.self_link
}

output "db_subnet_name" {
  description = "Database subnet name."
  value       = google_compute_subnetwork.database.name
}

output "db_subnet_self_link" {
  description = "Database subnet self link."
  value       = google_compute_subnetwork.database.self_link
}
