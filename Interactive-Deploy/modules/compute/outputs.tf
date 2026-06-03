output "instance_names" {
  description = "Compute instance names."
  value       = google_compute_instance.this[*].name
}

output "private_ips" {
  description = "Private IPs for compute instances."
  value       = google_compute_instance.this[*].network_interface[0].network_ip
}

output "public_ips" {
  description = "Public IPs for compute instances when enabled."
  value       = [for instance in google_compute_instance.this : try(instance.network_interface[0].access_config[0].nat_ip, null)]
}
