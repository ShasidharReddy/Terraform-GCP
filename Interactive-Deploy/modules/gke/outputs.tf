output "cluster_name" {
  description = "GKE cluster name."
  value       = google_container_cluster.this.name
}

output "cluster_endpoint" {
  description = "GKE API endpoint."
  value       = google_container_cluster.this.endpoint
}

output "kubeconfig_command" {
  description = "Command to fetch cluster credentials."
  value       = "gcloud container clusters get-credentials ${google_container_cluster.this.name} --region ${var.region} --project ${var.project_id}"
}
