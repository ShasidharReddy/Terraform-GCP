output "instance_name" {
  description = "Bastion instance name."
  value       = google_compute_instance.this.name
}

output "private_ip" {
  description = "Private IP address of the bastion host."
  value       = google_compute_instance.this.network_interface[0].network_ip
}

output "public_ip" {
  description = "Public IP address of the bastion host."
  value       = google_compute_instance.this.network_interface[0].access_config[0].nat_ip
}

output "ssh_command" {
  description = "Convenience SSH command for the bastion host."
  value       = "ssh ${var.ssh_user}@${google_compute_instance.this.network_interface[0].access_config[0].nat_ip}"
}
