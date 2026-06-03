terraform {
  backend "gcs" {
    bucket = "${bucket_name}"
    prefix = "interactive-deploy/${environment}"
  }
}
