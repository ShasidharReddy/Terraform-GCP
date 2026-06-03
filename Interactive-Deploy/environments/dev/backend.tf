terraform {
  backend "local" {
    path = "terraform.tfstate"
  }

  # For remote state in GCS, replace the local backend with:
  # backend "gcs" {
  #   bucket = "${bucket_name}"
  #   prefix = "interactive-deploy/${environment}"
  # }
}
