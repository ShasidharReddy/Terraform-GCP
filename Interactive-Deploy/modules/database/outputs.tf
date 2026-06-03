output "instance_name" {
  description = "Cloud SQL instance name."
  value       = google_sql_database_instance.this.name
}

output "connection_name" {
  description = "Cloud SQL connection name."
  value       = google_sql_database_instance.this.connection_name
}

output "private_ip" {
  description = "Cloud SQL private IP address."
  value       = google_sql_database_instance.this.private_ip_address
}

output "connection_string" {
  description = "Sensitive connection string for the application database."
  value       = format("%s://%s:%s@%s:%d/%s", var.engine == "postgres" ? "postgresql" : "mysql", var.db_user, var.db_password, google_sql_database_instance.this.private_ip_address, var.engine == "postgres" ? 5432 : 3306, var.db_name)
  sensitive   = true
}
